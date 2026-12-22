import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/calendar.dart';

/// Null means the sheet was closed. A result without a day ends the snooze.
class SnoozeChoice {
  const SnoozeChoice(this.day);
  final DateTime? day;
}

Future<SnoozeChoice?> showSnoozeSheet(
  BuildContext context, {
  required bool isSnoozed,
}) {
  final l10n = AppLocalizations.of(context)!;
  final format = DateFormat(
    'EEE d MMM',
    Localizations.localeOf(context).toString(),
  );
  final today = dateOnly(DateTime.now());
  DateTime next(int weekday) =>
      addDays(today, (weekday - today.weekday + 6) % 7 + 1);
  final tomorrow = addDays(today, 1);

  return showModalBottomSheet<SnoozeChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      Widget option(IconData icon, String label, DateTime day) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(format.format(day)),
        onTap: () => Navigator.of(ctx).pop(SnoozeChoice(day)),
      );

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.snoozeTitle,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              option(Icons.today, l10n.snoozeTomorrow, tomorrow),
              if (next(DateTime.saturday) != tomorrow)
                option(
                  Icons.weekend_outlined,
                  l10n.snoozeWeekend,
                  next(DateTime.saturday),
                ),
              if (next(DateTime.monday) != tomorrow)
                option(
                  Icons.next_week_outlined,
                  l10n.snoozeNextWeek,
                  next(DateTime.monday),
                ),
              ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(l10n.snoozePick),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: tomorrow,
                    firstDate: tomorrow,
                    lastDate: addDays(today, 365),
                  );
                  if (picked != null && ctx.mounted) {
                    Navigator.of(ctx).pop(SnoozeChoice(picked));
                  }
                },
              ),
              if (isSnoozed)
                ListTile(
                  leading: const Icon(Icons.undo),
                  title: Text(l10n.snoozeEnd),
                  onTap: () => Navigator.of(ctx).pop(const SnoozeChoice(null)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}
