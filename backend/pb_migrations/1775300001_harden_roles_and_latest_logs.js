/// <reference path="../pb_data/types.d.ts" />

// 1. Closes a privilege escalation: users could set is_admin / is_cleaner on
//    their own record.
// 2. Lets app admins manage other users' email and password (manageRule).
// 3. Cleaners can only log completions as themselves.
// 4. People can undo their own completions; admins can undo any.
// 5. Adds a view with the latest completion per chore, so the dashboard no
//    longer downloads the full history.
// 6. Keeps people signed in for 30 days (renewed on every visit) instead of 7.

migrate((app) => {
  const signedIn = '@request.auth.id != ""';
  const isAdmin = '@request.auth.is_admin = true';
  const cleanerScope = '(@request.auth.is_cleaner = false || chore.cleaner_enabled = true)';

  const users = app.findCollectionByNameOrId("users");
  users.updateRule =
    signedIn + ' && (' + isAdmin + ' || (@request.auth.id = id' +
    ' && @request.body.is_admin:changed = false' +
    ' && @request.body.is_cleaner:changed = false))';
  users.manageRule = signedIn + ' && ' + isAdmin;
  users.authToken.duration = 30 * 24 * 60 * 60;
  app.save(users);

  const logs = app.findCollectionByNameOrId("chore_logs");
  logs.createRule =
    signedIn + ' && (@request.auth.is_cleaner = false ||' +
    ' (chore.cleaner_enabled = true && completed_by = @request.auth.id))';
  logs.deleteRule =
    signedIn + ' && (' + isAdmin + ' || completed_by = @request.auth.id)';
  app.save(logs);

  const latest = new Collection({
    id: "pbc_5200000001",
    name: "chore_latest_logs",
    type: "view",
    listRule: signedIn + ' && ' + cleanerScope,
    viewRule: signedIn + ' && ' + cleanerScope,
    viewQuery:
      "SELECT l.id, l.chore, l.created FROM chore_logs l " +
      "WHERE l.id = (SELECT x.id FROM chore_logs x WHERE x.chore = l.chore " +
      "ORDER BY x.created DESC, x.id DESC LIMIT 1)",
  });
  app.save(latest);
}, (app) => {
  app.delete(app.findCollectionByNameOrId("chore_latest_logs"));

  const logs = app.findCollectionByNameOrId("chore_logs");
  logs.createRule =
    '@request.auth.id != "" && (@request.auth.is_cleaner = false || chore.cleaner_enabled = true)';
  logs.deleteRule = null;
  app.save(logs);

  const users = app.findCollectionByNameOrId("users");
  users.updateRule =
    '@request.auth.id != "" && (@request.auth.is_admin = true || @request.auth.id = id)';
  users.manageRule = null;
  users.authToken.duration = 7 * 24 * 60 * 60;
  app.save(users);
});
