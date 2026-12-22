/// <reference path="../pb_data/types.d.ts" />

// Optional Home Assistant due-reminder integration.
//
// Admins switch it on in the app settings, or set:
//   HA_DUE_WEBHOOK_URL=http://your-ha:8123/api/webhook/your-due-reminder-id
//
// Optional:
//   TZ=Europe/Amsterdam                 time zone of the schedule, default UTC
//   HA_DUE_REMINDER_CRON=0 8 * * *      schedule
//   HA_ACTION_SECRET=long-random-secret needed for the manual trigger and links
//   PUBLIC_BACKEND_URL=http://server    adds "complete" links to the digest

if ($os.getenv("TZ")) {
  try {
    $app.cron().setTimezone(new Timezone($os.getenv("TZ")));
  } catch (err) {
    console.error("Invalid TZ, reminders use UTC:", err);
  }
}

cronAdd("householdchores_due_reminders", $os.getenv("HA_DUE_REMINDER_CRON") || "0 8 * * *", () => {
  const lib = require(`${__hooks}/lib/chores.js`);
  try {
    lib.sendDigest($app);
  } catch (err) {
    console.error("Due reminder error:", err);
  }
});

routerAdd("POST", "/api/householdchores/reminders/send", (e) => {
  const lib = require(`${__hooks}/lib/chores.js`);
  const secret = $os.getenv("HA_ACTION_SECRET");
  const token = e.request.url.query().get("token");
  if (!secret || !$security.equal(token, secret)) {
    return e.json(401, { error: "Unauthorized" });
  }
  try {
    return e.json(200, lib.sendDigest($app));
  } catch (err) {
    console.error("Manual due reminder error:", err);
    return e.json(500, { error: "Could not send the digest. See the server log." });
  }
});

function completeFromReminder(e) {
  const lib = require(`${__hooks}/lib/chores.js`);
  const secret = $os.getenv("HA_ACTION_SECRET");
  if (!secret) return e.json(503, { error: "Action links are not configured" });

  let claims;
  try {
    claims = $security.parseJWT(e.request.url.query().get("token"), secret);
  } catch (_) {
    return e.json(401, { error: "Invalid or expired token" });
  }
  if (claims.source !== "householdchores_due_reminder" || !claims.choreId) {
    return e.json(401, { error: "Invalid token payload" });
  }

  try {
    const chore = $app.findRecordById("chores", claims.choreId);
    const answer = { ok: true, chore_id: chore.id, title: chore.getString("title") };

    // Links get opened twice (retries, link previews). If the chore was already
    // completed after this reminder was sent, do not log it again.
    const newest = lib.latestLog($app, chore.id);
    if (newest && lib.logTime(newest).getTime() >= (claims.issuedAt || 0)) {
      return e.json(200, { ...answer, already_completed: true });
    }

    const log = new Record($app.findCollectionByNameOrId("chore_logs"));
    log.set("chore", chore.id);
    log.set("notes", "Completed from Home Assistant reminder");
    if (claims.completedBy) {
      try {
        log.set("completed_by", $app.findRecordById("users", claims.completedBy).id);
      } catch (_) {}
    }
    $app.save(log);
    return e.json(200, answer);
  } catch (err) {
    console.error("Reminder action error:", err);
    return e.json(500, { error: "Could not complete the chore. See the server log." });
  }
}

routerAdd("GET", "/api/householdchores/actions/complete", completeFromReminder);
routerAdd("POST", "/api/householdchores/actions/complete", completeFromReminder);
