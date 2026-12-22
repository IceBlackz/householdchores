# syntax=docker/dockerfile:1
#
# Every download is pinned to a version and checksum, so a build cannot pick up
# something else. Dependabot proposes updates of the base images.

# ---------------------------------------------------------------------------
# Builds the web app and the Android APK. Runs on amd64 only; the images below
# work on amd64 and arm64.
FROM --platform=linux/amd64 eclipse-temurin:21-jdk-noble@sha256:94b1944cddd1829ecf6adec6f7b0dd9eb8727320d91309cf053ee9429baf5630 AS web-builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils zip && \
    rm -rf /var/lib/apt/lists/*

ENV ANDROID_HOME=/opt/android-sdk
ENV PATH="/opt/flutter/bin:/opt/android-sdk/cmdline-tools/latest/bin:$PATH"

ADD --checksum=sha256:c71a5ad028f8cd0ed744b0876beb0007f93d082a7ba3e215685bb2b6420da9d3 \
    https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip /tmp/tools.zip
RUN mkdir -p $ANDROID_HOME/cmdline-tools && \
    unzip -q /tmp/tools.zip -d /tmp/tools && \
    mv /tmp/tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest && \
    rm -rf /tmp/tools /tmp/tools.zip && \
    yes | sdkmanager --licenses > /dev/null && \
    sdkmanager "platform-tools" "platforms;android-37.0" "build-tools;36.0.0" > /dev/null

ADD --checksum=sha256:42e2c5ae1fb14b1653570b17d5f7b30d11cc3fb412d03e695ef8150bb8abf468 \
    https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.4-stable.tar.xz /tmp/flutter.tar.xz
RUN tar -xf /tmp/flutter.tar.xz -C /opt && rm /tmp/flutter.tar.xz && \
    git config --global --add safe.directory /opt/flutter && \
    flutter config --no-analytics > /dev/null && \
    flutter precache --android --web

WORKDIR /app

# Copy dependency manifests first so Docker can cache the pub get layer.
COPY frontend/pubspec.yaml frontend/pubspec.lock ./
RUN flutter pub get --enforce-lockfile

# Copy the rest of the frontend source and generate localizations.
COPY frontend/ .
RUN flutter gen-l10n

# Build the release web app. The PWA service worker is disabled because stale
# offline app-shell caches can otherwise keep serving old Flutter builds.
# --no-web-resources-cdn keeps the app from loading code from Google.
RUN flutter build web --release --wasm --pwa-strategy=none --no-web-resources-cdn && \
    APP_VERSION="$(grep '^version:' pubspec.yaml | awk '{print $2}' | tr -d '\r')" && \
    BUILD_ID="$(date -u +%Y%m%d%H%M%S)" && \
    printf '{"version":"%s","buildId":"%s","builtAt":"%s"}\n' "$APP_VERSION" "$BUILD_ID" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > build/web/version.json && \
    cp web/flutter_service_worker.js build/web/flutter_service_worker.js

# Also build the Android APK and publish it through the web install page.
RUN flutter build apk --release && \
    mkdir -p build/web/downloads && \
    cp build/app/outputs/flutter-apk/app-release.apk build/web/downloads/householdchores-latest.apk

# ---------------------------------------------------------------------------
FROM nginx:1.30.9-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce AS web

RUN apk upgrade --no-cache

COPY --from=web-builder /app/build/web /usr/share/nginx/html
COPY backend/nginx.conf /etc/nginx/conf.d/default.conf
COPY backend/nginx.pocketbase_proxy.conf /etc/nginx/pocketbase_proxy.conf
COPY backend/nginx.security_headers.conf /etc/nginx/security_headers.conf

EXPOSE 80

# ---------------------------------------------------------------------------
# Compiles PocketBase. go.sum pins the source of every module, and Go checks it.
FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS pocketbase-builder

# Set by Docker to the target platform, e.g. arm64 on a Raspberry Pi.
ARG TARGETARCH

WORKDIR /src
COPY backend/pocketbase/go.mod backend/pocketbase/go.sum ./
RUN go mod download
COPY backend/pocketbase/main.go ./
RUN version="$(go list -m -f '{{.Version}}' ganigeorgiev.com/pocketbase/pocketbase)" && \
    CGO_ENABLED=0 GOOS=linux GOARCH="$TARGETARCH" go build -trimpath \
      -ldflags="-s -w -X ganigeorgiev.com/pocketbase/pocketbase.Version=$version" \
      -o /out/pocketbase .

# ---------------------------------------------------------------------------
FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS pocketbase

RUN apk upgrade --no-cache && \
    apk add --no-cache ca-certificates su-exec tzdata && \
    addgroup -g 1000 pocketbase && \
    adduser -D -H -u 1000 -G pocketbase pocketbase

COPY --from=pocketbase-builder /out/pocketbase /pb/pocketbase

WORKDIR /pb

COPY backend/start-pocketbase.sh /start-pocketbase.sh
COPY backend/entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh /start-pocketbase.sh

EXPOSE 9010

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:9010/api/health || exit 1

ENTRYPOINT ["/entrypoint.sh"]

# ---------------------------------------------------------------------------
FROM nginx:1.30.9-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce AS app

RUN apk upgrade --no-cache && \
    apk add --no-cache ca-certificates su-exec tzdata && \
    addgroup -g 1000 pocketbase && \
    adduser -D -H -u 1000 -G pocketbase pocketbase

# Owned by root, so a compromised PocketBase cannot change its own code.
COPY --from=pocketbase-builder /out/pocketbase /pb/pocketbase
COPY backend/pb_migrations /pb/pb_migrations
COPY backend/pb_hooks /pb/pb_hooks
COPY --from=web-builder /app/build/web /usr/share/nginx/html
COPY backend/nginx.all-in-one.conf /etc/nginx/conf.d/default.conf
COPY backend/nginx.pocketbase_proxy.conf /etc/nginx/pocketbase_proxy.conf
COPY backend/nginx.security_headers.conf /etc/nginx/security_headers.conf
COPY backend/start-pocketbase.sh /start-pocketbase.sh
COPY backend/all-in-one-entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh /start-pocketbase.sh && chmod -R a+rX /pb

VOLUME ["/pb/pb_data"]
EXPOSE 80 9010

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/api/health || exit 1

ENTRYPOINT ["/entrypoint.sh"]
