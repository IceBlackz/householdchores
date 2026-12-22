/// <reference path="../pb_data/types.d.ts" />

// Completing a chore also updates the chore. This runs on the server because
// cleaners may not edit chores, and in one transaction so both succeed or fail.

onRecordCreate((e) => {
  const lib = require(`${__hooks}/lib/chores.js`);
  const record = e.record;

  // Offline completions bring their own time. Never accept the future, and
  // limit how far history can be rewritten.
  const now = Date.now();
  const given = record.getDateTime("completed_at").string();
  let time = given ? new Date(given.replace(" ", "T")).getTime() : now;
  if (isNaN(time) || time > now) time = now;
  time = Math.max(time, now - 60 * 24 * 60 * 60 * 1000);
  record.set("completed_at", new Date(time).toISOString().replace("T", " "));

  let chore = null;
  try {
    chore = e.app.findRecordById("chores", record.getString("chore"));
  } catch (_) {
    // Field validation reports the missing chore.
  }

  // A late offline completion must not undo newer changes.
  const newest = chore ? lib.latestLog(e.app, chore.id) : null;
  if (chore && (!newest || lib.logTime(newest).getTime() <= time)) {
    record.set(
      "undo_state",
      lib.applyCompletion(e.app, chore, record.getString("completed_by")),
    );
  }

  e.next();
}, "chore_logs");

// Undo: removing the newest completion puts the chore back as it was.
onRecordDeleteRequest((e) => {
  const lib = require(`${__hooks}/lib/chores.js`);
  const choreId = e.record.getString("chore");
  const newest = lib.latestLog($app, choreId);
  const isNewest = !!newest && newest.id === e.record.id;
  const undo = JSON.parse(e.record.getString("undo_state") || "null");

  e.next();

  if (!isNewest || !undo) return;
  try {
    const chore = $app.findRecordById("chores", choreId);
    for (const field of ["default_assignee", "onetimeonly_assignee", "snoozed_until"]) {
      chore.set(field, undo[field] || "");
    }
    $app.save(chore);
  } catch (err) {
    console.error("Could not restore the chore after an undo:", err);
  }
}, "chore_logs");
