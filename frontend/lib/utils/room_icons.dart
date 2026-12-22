import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../models/room.dart';

class RoomIconOption {
  const RoomIconOption({required this.key, required this.icon});

  final String key;
  final IconData icon;

  String label(AppLocalizations l10n) => switch (key) {
    'kitchen' => l10n.roomKindKitchen,
    'bathroom' => l10n.roomKindBathroom,
    'toilet' => l10n.roomKindToilet,
    'bedroom' => l10n.roomKindBedroom,
    'dressing' => l10n.roomKindDressing,
    'living' => l10n.roomKindLiving,
    'dining' => l10n.roomKindDining,
    'hallway' => l10n.roomKindHallway,
    'garden' => l10n.roomKindGarden,
    'laundry' => l10n.roomKindLaundry,
    'utility' => l10n.roomKindUtility,
    'pantry' => l10n.roomKindPantry,
    'garage' => l10n.roomKindGarage,
    'office' => l10n.roomKindOffice,
    'attic' => l10n.roomKindAttic,
    'basement' => l10n.roomKindBasement,
    'storage' => l10n.roomKindStorage,
    _ => l10n.roomKindRoom,
  };
}

const roomIconOptions = [
  RoomIconOption(key: 'room', icon: Icons.meeting_room_outlined),
  RoomIconOption(key: 'kitchen', icon: Icons.kitchen),
  RoomIconOption(key: 'bathroom', icon: Icons.bathtub),
  RoomIconOption(key: 'toilet', icon: Icons.wc),
  RoomIconOption(key: 'bedroom', icon: Icons.bed),
  RoomIconOption(key: 'dressing', icon: Icons.checkroom),
  RoomIconOption(key: 'living', icon: Icons.weekend),
  RoomIconOption(key: 'dining', icon: Icons.table_restaurant),
  RoomIconOption(key: 'hallway', icon: Icons.door_front_door),
  RoomIconOption(key: 'garden', icon: Icons.yard),
  RoomIconOption(key: 'laundry', icon: Icons.local_laundry_service),
  RoomIconOption(key: 'utility', icon: Icons.inventory_2_outlined),
  RoomIconOption(key: 'pantry', icon: Icons.shelves),
  RoomIconOption(key: 'garage', icon: Icons.garage_outlined),
  RoomIconOption(key: 'office', icon: Icons.desk_outlined),
  RoomIconOption(key: 'attic', icon: Icons.roofing),
  RoomIconOption(key: 'basement', icon: Icons.foundation),
  RoomIconOption(key: 'storage', icon: Icons.inventory),
];

RoomIconOption roomIconOptionForKey(String key) {
  final normalized = key.trim().toLowerCase();
  for (final option in roomIconOptions) {
    if (option.key == normalized) return option;
  }
  return roomIconOptions.first;
}

IconData iconForRoom(Room room) => roomIconOptionForKey(roomKind(room)).icon;

/// The icon key of a room: the chosen one, or a guess based on its name.
String roomKind(Room room) {
  final configured = room.icon.trim();
  if (configured.isNotEmpty) return roomIconOptionForKey(configured).key;

  final name = room.name.toLowerCase();
  if (_containsAny(name, ['utility', 'bijkeuken', 'scullery'])) {
    return 'utility';
  }
  if (_containsAny(name, ['kitchen', 'keuken'])) return 'kitchen';
  if (_containsAny(name, ['toilet', 'wc'])) return 'toilet';
  if (_containsAny(name, ['bath', 'badkamer'])) return 'bathroom';
  if (_containsAny(name, ['bed', 'slaapkamer'])) return 'bedroom';
  if (_containsAny(name, ['dressing', 'kleedkamer'])) return 'dressing';
  if (_containsAny(name, ['living', 'woonkamer', 'lounge'])) {
    return 'living';
  }
  if (_containsAny(name, ['dining', 'eetkamer'])) {
    return 'dining';
  }
  if (_containsAny(name, ['hall', 'hallway', 'entry', 'gang', 'hal'])) {
    return 'hallway';
  }
  if (_containsAny(name, ['garden', 'tuin'])) return 'garden';
  if (_containsAny(name, ['laundry', 'washok', 'wasruimte'])) {
    return 'laundry';
  }
  if (_containsAny(name, ['pantry', 'voorraadkast'])) return 'pantry';
  if (name.contains('garage')) return 'garage';
  if (_containsAny(name, ['office', 'study', 'kantoor', 'werkkamer'])) {
    return 'office';
  }
  if (_containsAny(name, ['attic', 'zolder'])) return 'attic';
  if (_containsAny(name, ['basement', 'kelder'])) return 'basement';
  if (_containsAny(name, ['storage', 'berging', 'kast'])) {
    return 'storage';
  }
  return 'room';
}

bool _containsAny(String value, List<String> needles) {
  return needles.any(value.contains);
}
