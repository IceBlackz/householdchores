/// <reference path="../pb_data/types.d.ts" />

// Keeps server administration off the public address.
//
// nginx marks every request that arrives through the web port with X-HC-Public.
// The PocketBase admin panel and superuser accounts then only work through port
// 9010, which should stay inside the home network. A superuser can run SQL and
// restore backups, so a stolen or guessed password must not be enough.
//
// Set ALLOW_PUBLIC_ADMIN=true to switch this off.

routerUse((e) => {
  const isPublic =
    e.request.header.get("X-HC-Public") === "1" &&
    $os.getenv("ALLOW_PUBLIC_ADMIN") !== "true";
  if (!isPublic) return e.next();

  const path = e.request.url.path;
  if (path === "/_" || path.startsWith("/_/")) throw new NotFoundError();
  if (e.auth && e.auth.isSuperuser()) throw new NotFoundError();

  // Refuse before the password check, so nothing can be learned from replies.
  const match = path.match(/^\/api\/collections\/([^/]+)/);
  if (match) {
    let name = "";
    try {
      name = $app.findCachedCollectionByNameOrId(match[1]).name;
    } catch (_) {}
    if (name === "_superusers") throw new NotFoundError();
  }
  return e.next();
});

// Safety net for any sign-in route the check above does not know.
onRecordAuthRequest((e) => {
  const isPublic =
    e.requestInfo().headers["x_hc_public"] === "1" &&
    $os.getenv("ALLOW_PUBLIC_ADMIN") !== "true";
  if (isPublic) throw new NotFoundError();
  return e.next();
}, "_superusers");
