/// <reference path="../pb_data/types.d.ts" />

// A one-time assignee covers a single round, so clear it once the chore is
// completed. This runs on the server because cleaners may not edit chores.

onRecordAfterCreateSuccess((e) => {
  try {
    const chore = $app.findRecordById("chores", e.record.getString("chore"));
    if (chore.getString("onetimeonly_assignee")) {
      chore.set("onetimeonly_assignee", "");
      $app.save(chore);
    }
  } catch (err) {
    console.error("Could not clear one-time assignee:", err);
  }

  e.next();
}, "chore_logs");
