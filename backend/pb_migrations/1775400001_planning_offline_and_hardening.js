/// <reference path="../pb_data/types.d.ts" />

// Planning: snooze, one-off chores, and rotating assignees.
// Offline: completions carry their own time, so they can be sent later.
// Security: rate limits, private photos, admin-only webhook URL.

migrate((app) => {
  const signedIn = '@request.auth.id != ""';
  const isAdmin = '@request.auth.is_admin = true';
  const cleanerScope =
    '(@request.auth.is_cleaner = false || chore.cleaner_enabled = true)';

  // Calendar days are stored as text, so they mean the same day everywhere.
  const day = { type: "text", max: 10, pattern: "^\\d{4}-\\d{2}-\\d{2}$" };

  const chores = app.findCollectionByNameOrId("chores");
  chores.fields.add(new Field({ ...day, id: "text_snoozed01", name: "snoozed_until" }));
  chores.fields.add(new Field({ ...day, id: "text_duedate01", name: "due_date" }));
  chores.fields.add(new Field({ id: "bool_oneoff001", name: "one_off", type: "bool" }));
  chores.fields.add(new Field({
    id: "rel_rotation01",
    name: "rotation",
    type: "relation",
    collectionId: "_pb_users_auth_",
    maxSelect: 20,
  }));
  app.save(chores);

  const logs = app.findCollectionByNameOrId("chore_logs");
  logs.fields.add(new Field({ id: "date_complat01", name: "completed_at", type: "date" }));
  // What the completion changed on the chore, so it can be undone.
  logs.fields.add(new Field({
    id: "json_undo00001", name: "undo_state", type: "json", hidden: true, maxSize: 2000,
  }));
  for (const name of ["photo_before", "photo_after"]) {
    const photo = logs.fields.getByName(name);
    photo.protected = true;
    photo.maxSelect = 5;
    photo.maxSize = 10 * 1024 * 1024;
    photo.mimeTypes = ["image/jpeg", "image/png", "image/webp", "image/heic", "image/gif"];
  }
  // The app never edits completions.
  logs.updateRule = signedIn + " && " + isAdmin;
  logs.indexes = [
    ...logs.indexes,
    "CREATE INDEX idx_chore_logs_chore_completed ON chore_logs (chore, completed_at DESC)",
  ];
  app.save(logs);
  app.db().newQuery("UPDATE chore_logs SET completed_at = created").execute();

  const latest = app.findCollectionByNameOrId("chore_latest_logs");
  latest.viewQuery =
    "SELECT l.id, l.chore, l.created, l.completed_at FROM chore_logs l " +
    "WHERE l.id = (SELECT x.id FROM chore_logs x WHERE x.chore = l.chore " +
    "ORDER BY x.completed_at DESC, x.id DESC LIMIT 1)";
  latest.listRule = signedIn + " && " + cleanerScope;
  latest.viewRule = signedIn + " && " + cleanerScope;
  app.save(latest);

  // Anyone with a webhook URL can call it, so only admins may read it.
  const settings = app.findCollectionByNameOrId("app_settings");
  const readable = signedIn + ' && (key != "home_assistant" || ' + isAdmin + ")";
  settings.listRule = readable;
  settings.viewRule = readable;
  app.save(settings);
  try {
    const record = app.findFirstRecordByFilter("app_settings", 'key = "notification_settings"');
    const value = JSON.parse(record.getString("value") || "{}");
    const moved = {
      dueDigestEnabled: value.homeAssistantDueRemindersEnabled === true,
      webhookUrl: value.homeAssistantWebhookUrl || "",
    };
    delete value.homeAssistantDueRemindersEnabled;
    delete value.homeAssistantWebhookUrl;
    record.set("value", value);
    app.save(record);
    const target = new Record(settings);
    target.set("key", "home_assistant");
    target.set("value", moved);
    app.save(target);
  } catch (_) {
    // No settings saved yet.
  }

  const users = app.findCollectionByNameOrId("users");
  users.fields.getByName("password").min = 10;
  // There is no mail server, so login alerts only produce errors.
  users.authAlert.enabled = false;
  app.save(users);

  const config = app.settings();
  config.rateLimits.enabled = true;
  config.rateLimits.rules = [
    { label: "*:auth", audience: "", duration: 60, maxRequests: 10 },
    { label: "*:create", audience: "", duration: 10, maxRequests: 60 },
    { label: "/api/", audience: "", duration: 10, maxRequests: 400 },
  ];
  // nginx passes the visitor address, so limits apply per visitor.
  config.trustedProxy.headers = ["X-Real-IP"];
  app.save(config);
}, (app) => {
  const config = app.settings();
  config.rateLimits.enabled = false;
  config.trustedProxy.headers = [];
  app.save(config);

  const users = app.findCollectionByNameOrId("users");
  users.fields.getByName("password").min = 8;
  app.save(users);

  const settings = app.findCollectionByNameOrId("app_settings");
  settings.listRule = '@request.auth.id != ""';
  settings.viewRule = '@request.auth.id != ""';
  app.save(settings);

  const latest = app.findCollectionByNameOrId("chore_latest_logs");
  latest.viewQuery =
    "SELECT l.id, l.chore, l.created FROM chore_logs l " +
    "WHERE l.id = (SELECT x.id FROM chore_logs x WHERE x.chore = l.chore " +
    "ORDER BY x.created DESC, x.id DESC LIMIT 1)";
  app.save(latest);

  const logs = app.findCollectionByNameOrId("chore_logs");
  logs.indexes = logs.indexes.filter((i) => !i.includes("chore_completed"));
  logs.fields.removeByName("completed_at");
  logs.fields.removeByName("undo_state");
  logs.fields.getByName("photo_before").protected = false;
  logs.fields.getByName("photo_after").protected = false;
  app.save(logs);

  const chores = app.findCollectionByNameOrId("chores");
  for (const name of ["snoozed_until", "due_date", "one_off", "rotation"]) {
    chores.fields.removeByName(name);
  }
  app.save(chores);
});
