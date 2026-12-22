// Shared by the hooks. Each hook handler runs in its own context, so load this
// inside the handler: const lib = require(`${__hooks}/lib/chores.js`);

function startOfDay(date) {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate());
}

function isoDay(date) {
  const pad = (n) => String(n).padStart(2, "0");
  return date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate());
}

function parseDay(value) {
  const parts = String(value || "").split("-").map(Number);
  return parts.length === 3 && parts[0] ? new Date(parts[0], parts[1] - 1, parts[2]) : null;
}

function currentSeason(date) {
  const month = date.getMonth() + 1;
  if (month >= 3 && month <= 5) return "Spring";
  if (month >= 6 && month <= 8) return "Summer";
  if (month >= 9 && month <= 11) return "Autumn";
  return "Winter";
}

// Clamps to the last day of the month: 31 January + 1 month = 28 February.
function addMonths(date, months) {
  const lastDay = new Date(date.getFullYear(), date.getMonth() + months + 1, 0).getDate();
  return new Date(date.getFullYear(), date.getMonth() + months, Math.min(date.getDate(), lastDay));
}

function addInterval(base, value, unit) {
  switch (unit) {
    case "weeks":
      return new Date(base.getFullYear(), base.getMonth(), base.getDate() + value * 7);
    case "months":
      return addMonths(base, value);
    case "quarters":
      return addMonths(base, value * 3);
    case "years":
      return addMonths(base, value * 12);
    default:
      return new Date(base.getFullYear(), base.getMonth(), base.getDate() + value);
  }
}

function latestLog(app, choreId) {
  const logs = app.findRecordsByFilter(
    "chore_logs", "chore = {:chore}", "-completed_at,-id", 1, 0, { chore: choreId },
  );
  return logs.length > 0 ? logs[0] : null;
}

function logTime(log) {
  const value = log.getDateTime("completed_at").string() || log.getDateTime("created").string();
  return new Date(value.replace(" ", "T"));
}

// The status of a chore, or null when nothing is due today.
function dueStatus(chore, log, now) {
  const today = startOfDay(now);
  const season = currentSeason(now);
  const choreSeason = chore.getString("season");
  if (choreSeason && choreSeason !== "All" && choreSeason !== season) return null;

  const snoozed = parseDay(chore.getString("snoozed_until"));
  if (snoozed && snoozed > today) return null;

  let due = null;
  let max = null;
  if (chore.getBool("one_off")) {
    if (log) return null;
    due = parseDay(chore.getString("due_date"));
    // Without a date it can be done at any time, so it is never due.
    if (!due) return null;
  } else {
    if (!log) return { status: "never_completed", daysOverdue: 0, due: null, max: null };
    const unit = chore.getString("interval_unit") || "days";
    const override = chore.getInt("season_" + season.toLowerCase() + "_override");
    const desired = override > 0 ? override : chore.getInt("interval_desired_days");
    due = addInterval(startOfDay(logTime(log)), desired, unit);
    max = addInterval(startOfDay(logTime(log)), chore.getInt("interval_max_days"), unit);
  }
  if (due > today) return null;

  const daysOverdue = Math.round((today.getTime() - due.getTime()) / 86400000);
  const status = max && max < today ? "critical" : daysOverdue > 0 ? "overdue" : "due";
  return { status: status, daysOverdue: daysOverdue, due: due, max: max };
}

// Updates the chore after a completion: the turn passes on, and one-time
// assignee and snooze end. Returns the old values.
function applyCompletion(app, chore, completedBy) {
  const before = {
    default_assignee: chore.getString("default_assignee"),
    onetimeonly_assignee: chore.getString("onetimeonly_assignee"),
    snoozed_until: chore.getString("snoozed_until"),
  };

  const rotation = chore.getStringSlice("rotation");
  if (rotation.length > 1) {
    let index = rotation.indexOf(completedBy);
    if (index < 0) index = rotation.indexOf(before.default_assignee);
    chore.set("default_assignee", rotation[(index + 1) % rotation.length]);
  }
  chore.set("onetimeonly_assignee", "");
  chore.set("snoozed_until", "");

  const changed =
    before.onetimeonly_assignee ||
    before.snoozed_until ||
    chore.getString("default_assignee") !== before.default_assignee;
  if (changed) app.save(chore);
  return before;
}

function homeAssistantSettings(app) {
  let saved = {};
  try {
    const record = app.findFirstRecordByFilter("app_settings", 'key = "home_assistant"');
    // record.get() returns raw bytes for JSON fields, so parse the string.
    saved = JSON.parse(record.getString("value") || "{}") || {};
  } catch (_) {}
  const envUrl = $os.getenv("HA_DUE_WEBHOOK_URL");
  return {
    enabled: saved.dueDigestEnabled === true || !!envUrl,
    webhookUrl: saved.webhookUrl || envUrl,
  };
}

function completeUrl(choreId, completedBy) {
  const publicUrl = ($os.getenv("PUBLIC_BACKEND_URL") || "").replace(/\/+$/, "");
  const secret = $os.getenv("HA_ACTION_SECRET");
  if (!publicUrl || !secret) return "";

  const ttl = parseInt($os.getenv("HA_ACTION_TOKEN_TTL_SECONDS") || "259200", 10);
  const token = $security.createJWT(
    {
      source: "householdchores_due_reminder",
      choreId: choreId,
      completedBy: completedBy || "",
      issuedAt: Date.now(),
    },
    secret,
    isNaN(ttl) || ttl <= 0 ? 259200 : ttl,
  );
  return publicUrl + "/api/householdchores/actions/complete?token=" + encodeURIComponent(token);
}

function dueItems(app) {
  const now = new Date();
  const items = [];
  for (const chore of app.findRecordsByFilter("chores", "id != ''", "title", 0, 0)) {
    const state = dueStatus(chore, latestLog(app, chore.id), now);
    if (!state) continue;

    const assignee =
      chore.getString("onetimeonly_assignee") || chore.getString("default_assignee");
    let assigneeName = "";
    if (assignee) {
      try {
        assigneeName = app.findRecordById("users", assignee).getString("name");
      } catch (_) {}
    }
    items.push({
      chore_id: chore.id,
      title: chore.getString("title"),
      description: chore.getString("description"),
      assignee_id: assignee,
      assignee_name: assigneeName,
      status: state.status,
      days_overdue: state.daysOverdue,
      due_date: state.due ? isoDay(state.due) : null,
      max_due_date: state.max ? isoDay(state.max) : null,
      complete_url: completeUrl(chore.id, assignee),
    });
  }

  const rank = { critical: 0, never_completed: 1, overdue: 2, due: 3 };
  items.sort((a, b) => rank[a.status] - rank[b.status] || a.title.localeCompare(b.title));
  return items;
}

// Sends the daily digest to Home Assistant.
function sendDigest(app) {
  const settings = homeAssistantSettings(app);
  if (!settings.enabled) return { sent: false, reason: "The due digest is switched off", items: [] };
  if (!settings.webhookUrl) return { sent: false, reason: "No webhook URL is set", items: [] };

  const items = dueItems(app);
  if (items.length === 0) return { sent: false, reason: "No due chores", items: [] };

  const res = $http.send({
    url: settings.webhookUrl,
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      source: "householdchores_due_reminder",
      generated_at: new Date().toISOString(),
      actionable: items.some((item) => !!item.complete_url),
      count: items.length,
      items: items,
    }),
    timeout: 10,
  });
  return {
    sent: res.statusCode >= 200 && res.statusCode < 300,
    status_code: res.statusCode,
    items: items,
  };
}

module.exports = { applyCompletion, latestLog, logTime, sendDigest };
