import 'package:material_ui/material_ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/chore.dart';
import '../../../models/due_state.dart';
import '../../../utils/calendar.dart';
import '../../../utils/labels.dart';
import '../../../utils/room_icons.dart';

enum _ChoreTileAction { snooze, history, edit, delete }

class ChoreListTile extends StatelessWidget {
  const ChoreListTile({
    super.key,
    required this.chore,
    required this.status,
    required this.currentUserId,
    required this.onTap,
    this.outOfSeason = false,
    this.isCompleting = false,
    this.onSnooze,
    this.onEdit,
    this.onDelete,
    this.onHistory,
    this.onQuickComplete,
  });

  final Chore chore;

  final ChoreStatus status;
  final String currentUserId;
  final VoidCallback? onTap;

  /// Shows the season instead of a due date.
  final bool outOfSeason;
  final bool isCompleting;
  final VoidCallback? onSnooze;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onHistory;
  final VoidCallback? onQuickComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMine = chore.activeAssigneeId == currentUserId;
    final assignee = chore.activeAssignee;
    final state = status.state;
    final isCritical = !outOfSeason && state == DueState.critical;
    final mutedColor = colorScheme.onSurfaceVariant;

    Color shade(MaterialColor color) =>
        isDark ? color.shade300 : color.shade800;

    final today = DateTime.now();
    final (String dueText, Color dueColor) = outOfSeason
        ? (seasonLabel(l10n, chore.season), mutedColor)
        : switch (state) {
            DueState.neverCompleted => (l10n.neverCompleted, shade(Colors.red)),
            DueState.critical => (
              l10n.pastDeadline(-daysBetween(today, status.deadline!)),
              isDark ? Colors.red.shade200 : Colors.red.shade900,
            ),
            DueState.overdue => (
              l10n.overdue(-daysBetween(today, status.due!)),
              isDark ? Colors.orange.shade300 : Colors.orange.shade900,
            ),
            DueState.dueToday => (
              l10n.dueToday,
              isDark ? Colors.orange.shade300 : Colors.orange.shade900,
            ),
            DueState.upcoming => (
              l10n.dueInDays(daysBetween(today, status.due!)),
              shade(Colors.green),
            ),
            DueState.snoozed => (
              l10n.snoozedUntil(dayLabel(context, status.due!)),
              mutedColor,
            ),
            DueState.anytime => (l10n.groupAnytime, mutedColor),
          };

    // Blended with the surface, so the card stays opaque.
    Color tint(Color color, double alpha) =>
        Color.alphaBlend(color.withValues(alpha: alpha), colorScheme.surface);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      clipBehavior: Clip.antiAlias,
      // Critical overrides the "assigned to me" tint.
      color: isCritical
          ? tint(colorScheme.errorContainer, isDark ? 0.4 : 0.6)
          : isMine && !outOfSeason
          ? tint(colorScheme.primaryContainer, isDark ? 0.3 : 0.28)
          : colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        onLongPress: onHistory,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      chore.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (isCompleting)
                    const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (onQuickComplete != null)
                    IconButton(
                      icon: Icon(
                        Icons.check_circle_outline,
                        color: shade(Colors.green),
                      ),
                      tooltip: l10n.quickComplete,
                      onPressed: onQuickComplete,
                    ),
                  if (onSnooze != null ||
                      onHistory != null ||
                      onEdit != null ||
                      onDelete != null)
                    PopupMenuButton<_ChoreTileAction>(
                      tooltip: l10n.taskActions,
                      icon: const Icon(Icons.more_vert),
                      onSelected: (action) => switch (action) {
                        _ChoreTileAction.snooze => onSnooze?.call(),
                        _ChoreTileAction.history => onHistory?.call(),
                        _ChoreTileAction.edit => onEdit?.call(),
                        _ChoreTileAction.delete => onDelete?.call(),
                      },
                      itemBuilder: (context) => [
                        if (onSnooze != null)
                          PopupMenuItem(
                            value: _ChoreTileAction.snooze,
                            child: _ActionMenuItem(
                              icon: Icons.snooze,
                              label: l10n.notToday,
                            ),
                          ),
                        if (onHistory != null)
                          PopupMenuItem(
                            value: _ChoreTileAction.history,
                            child: _ActionMenuItem(
                              icon: Icons.history,
                              label: l10n.viewHistory,
                            ),
                          ),
                        if (onEdit != null)
                          PopupMenuItem(
                            value: _ChoreTileAction.edit,
                            child: _ActionMenuItem(
                              icon: Icons.edit_outlined,
                              label: l10n.editChoreTooltip,
                            ),
                          ),
                        if (onDelete != null)
                          PopupMenuItem(
                            value: _ChoreTileAction.delete,
                            child: _ActionMenuItem(
                              icon: Icons.delete_outline,
                              label: l10n.deleteChoreTooltip,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
              if (chore.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 10, bottom: 8),
                  child: Text(
                    chore.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: mutedColor),
                  ),
                ),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusPill(
                    text: dueText,
                    color: dueColor,
                    isCritical: isCritical,
                  ),
                  if (chore.hasOneTimeOverride)
                    _MetaChip(
                      icon: Icons.swap_horiz,
                      label: l10n.covering(assignee!.displayName),
                      color: isDark
                          ? Colors.orange.shade300
                          : Colors.orange.shade900,
                    )
                  else
                    _MetaChip(
                      icon: Icons.person,
                      label: assignee?.displayName ?? l10n.unassigned,
                      color: assignee == null ? mutedColor : shade(Colors.teal),
                    ),
                  if (chore.hasRotation)
                    _MetaChip(
                      icon: Icons.autorenew,
                      label: l10n.takeTurns,
                      color: mutedColor,
                    ),
                  if (chore.oneOff)
                    _MetaChip(
                      icon: Icons.looks_one_outlined,
                      label: l10n.oneOffShort,
                      color: mutedColor,
                    ),
                  if (chore.room != null)
                    _MetaChip(
                      icon: iconForRoom(chore.room!),
                      label: chore.room!.name,
                      color: mutedColor,
                    ),
                  if (!outOfSeason &&
                      chore.season.isNotEmpty &&
                      chore.season != 'All')
                    _MetaChip(
                      icon: Icons.eco,
                      label: seasonLabel(l10n, chore.season),
                      color: mutedColor,
                    ),
                  if (chore.cleanerEnabled)
                    _MetaChip(
                      icon: Icons.cleaning_services_outlined,
                      label: l10n.cleaner,
                      color: mutedColor,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionMenuItem extends StatelessWidget {
  const _ActionMenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Flexible(child: Text(label)),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.text,
    required this.color,
    required this.isCritical,
  });

  final String text;
  final Color color;
  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: isCritical ? 2 : 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCritical) ...[
            Icon(Icons.warning_amber_rounded, color: color, size: 14),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
