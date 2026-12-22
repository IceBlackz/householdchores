import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';
import '../utils/room_icons.dart';
import 'room.dart';

/// A ready-made chore in the user's language, used for templates and for
/// suggestions per room.
class ChorePreset {
  const ChorePreset({
    required this.id,
    required this.title,
    required this.description,
    required this.desiredInterval,
    required this.maxInterval,
    this.intervalUnit = IntervalUnits.days,
  });

  final String id;
  final String title;
  final String description;
  final int desiredInterval;
  final int maxInterval;
  final String intervalUnit;

  Map<String, dynamic> toChoreBody(String roomId) {
    return {
      'title': title,
      'description': description,
      'interval_desired_days': desiredInterval,
      'interval_max_days': maxInterval,
      'interval_unit': intervalUnit,
      'season': 'All',
      'room': roomId,
    };
  }
}

class ChorePresets {
  static List<ChorePreset> templates(AppLocalizations l10n) => [
    ChorePreset(
      id: 'kitchenReset',
      title: l10n.libraryKitchenReset,
      description: l10n.libraryKitchenResetBody,
      desiredInterval: 1,
      maxInterval: 2,
    ),
    ChorePreset(
      id: 'bathroom',
      title: l10n.libraryBathroom,
      description: l10n.libraryBathroomBody,
      desiredInterval: 7,
      maxInterval: 14,
    ),
    ChorePreset(
      id: 'laundry',
      title: l10n.libraryLaundry,
      description: l10n.libraryLaundryBody,
      desiredInterval: 3,
      maxInterval: 7,
    ),
    ChorePreset(
      id: 'bins',
      title: l10n.libraryBins,
      description: l10n.libraryBinsBody,
      desiredInterval: 1,
      maxInterval: 1,
      intervalUnit: IntervalUnits.weeks,
    ),
    ChorePreset(
      id: 'guests',
      title: l10n.libraryGuests,
      description: l10n.libraryGuestsBody,
      desiredInterval: 1,
      maxInterval: 2,
    ),
  ];

  /// Suggestions follow the room's icon, which is matched on Dutch and English
  /// room names when none was chosen.
  static List<ChorePreset> forRoom(Room room, AppLocalizations l10n) {
    final kind = roomKind(room);
    return [
      ChorePreset(
        id: 'floor',
        title: l10n.libraryFloor,
        description: l10n.libraryFloorBody,
        desiredInterval: 7,
        maxInterval: 14,
      ),
      ChorePreset(
        id: 'windows',
        title: l10n.libraryWindows,
        description: l10n.libraryWindowsBody,
        desiredInterval: 1,
        maxInterval: 3,
        intervalUnit: IntervalUnits.months,
      ),
      ChorePreset(
        id: 'dust',
        title: l10n.libraryDust,
        description: l10n.libraryDustBody,
        desiredInterval: 14,
        maxInterval: 30,
      ),
      ChorePreset(
        id: 'trash',
        title: l10n.libraryTrash,
        description: l10n.libraryTrashBody,
        desiredInterval: 7,
        maxInterval: 10,
      ),
      ChorePreset(
        id: 'tidy',
        title: l10n.libraryTidy,
        description: l10n.libraryTidyBody,
        desiredInterval: 3,
        maxInterval: 7,
      ),
      if (kind == 'bathroom' || kind == 'toilet') ...[
        ChorePreset(
          id: 'toilet',
          title: l10n.libraryToilet,
          description: l10n.libraryToiletBody,
          desiredInterval: 7,
          maxInterval: 10,
        ),
        ChorePreset(
          id: 'sink_mirror',
          title: l10n.librarySinkMirror,
          description: l10n.librarySinkMirrorBody,
          desiredInterval: 7,
          maxInterval: 14,
        ),
      ],
      if (kind == 'kitchen') ...[
        ChorePreset(
          id: 'counters',
          title: l10n.libraryCounters,
          description: l10n.libraryCountersBody,
          desiredInterval: 1,
          maxInterval: 2,
        ),
        ChorePreset(
          id: 'fridge',
          title: l10n.libraryFridge,
          description: l10n.libraryFridgeBody,
          desiredInterval: 14,
          maxInterval: 30,
        ),
      ],
      if (kind == 'bedroom')
        ChorePreset(
          id: 'bedding',
          title: l10n.libraryBedding,
          description: l10n.libraryBeddingBody,
          desiredInterval: 14,
          maxInterval: 21,
        ),
    ];
  }
}
