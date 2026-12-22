#!/bin/sh
# Starts PocketBase as an unprivileged user. Files that PocketBase creates in
# pb_data belong to user 1000 on the host.
set -eu

DATA=/pb/pb_data
RUN_AS="su-exec pocketbase"

mkdir -p "$DATA"
# Data of versions before 1.3 belongs to root.
if ! chown -R pocketbase:pocketbase "$DATA" 2>/dev/null; then
  if ! $RUN_AS test -w "$DATA"; then
    echo "WARNING: cannot give the pocketbase user access to $DATA, so" >&2
    echo "PocketBase runs as root. Check the permissions of this folder." >&2
    RUN_AS=""
  fi
fi

case "${ADMIN_PASSWORD:-}" in
  "") ;;
  change-this-password | choose-a-strong-password | your_secure_password_here)
    echo "WARNING: ADMIN_PASSWORD still has the example value and is ignored." >&2
    echo "Choose your own password to use the PocketBase admin panel." >&2
    ;;
  *)
    if [ -n "${ADMIN_EMAIL:-}" ]; then
      $RUN_AS /pb/pocketbase superuser upsert "$ADMIN_EMAIL" "$ADMIN_PASSWORD"
    fi
    ;;
esac

# PocketBase does not need the password after this point.
unset ADMIN_PASSWORD ADMIN_EMAIL
exec $RUN_AS /pb/pocketbase serve --http=0.0.0.0:9010
