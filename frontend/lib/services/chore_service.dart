import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';
import '../constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/chore.dart';
import '../models/chore_history_entry.dart';
import '../models/chore_log.dart';
import '../models/chore_snapshot.dart';
import '../models/pending_completion.dart';
import '../models/room.dart';
import '../utils/calendar.dart';
import 'pocketbase_service.dart';

class ChoreService {
  PocketBase get _pb => PocketBaseService().client;

  // --------------------------------------------------------------------------
  // Chores
  // --------------------------------------------------------------------------

  static const _choreExpand = 'default_assignee,onetimeonly_assignee,room';

  Future<List<Chore>> fetchChores() async {
    final records = await _pb
        .collection(Collections.chores)
        .getFullList(expand: _choreExpand);
    return records.map(Chore.fromRecord).toList();
  }

  /// Loads all chores with their latest completion.
  Future<ChoreSnapshot> fetchSnapshot() async {
    final (chores, latest) = await (
      _pb.collection(Collections.chores).getFullList(expand: _choreExpand),
      _pb
          .collection(Collections.choreLatestLogs)
          .getFullList(fields: 'chore,completed_at'),
    ).wait;
    return ChoreSnapshot.fromRecords(chores, {
      for (final record in latest)
        record.getStringValue('chore'): DateTime.parse(
          record.getStringValue('completed_at'),
        ),
    });
  }

  Future<void> createChore(Map<String, dynamic> body) async {
    await _pb.collection(Collections.chores).create(body: body);
  }

  Future<void> updateChore(String id, Map<String, dynamic> body) async {
    await _pb.collection(Collections.chores).update(id, body: body);
  }

  Future<void> deleteChore(String id) async {
    await _pb.collection(Collections.chores).delete(id);
  }

  Future<List<Chore>> fetchChoresForRoom(String roomId) async {
    final records = await _pb
        .collection(Collections.chores)
        .getFullList(filter: 'room="$roomId"', expand: _choreExpand);
    return records.map(Chore.fromRecord).toList();
  }

  // --------------------------------------------------------------------------
  // Chore Logs
  // --------------------------------------------------------------------------

  Future<List<ChoreLog>> fetchLogs(String choreId) async {
    final records = await _pb
        .collection(Collections.choreLogs)
        .getFullList(
          filter: 'chore="$choreId"',
          sort: '-completed_at',
          expand: 'completed_by',
        );
    return records.map(ChoreLog.fromRecord).toList();
  }

  Future<List<ChoreHistoryEntry>> fetchRecentHistory({int limit = 100}) async {
    final records = await _pb
        .collection(Collections.choreLogs)
        .getList(
          page: 1,
          perPage: limit,
          sort: '-completed_at',
          expand:
              'completed_by,chore,chore.default_assignee,chore.onetimeonly_assignee,chore.room',
        );

    return records.items.map((record) {
      Chore? chore;
      try {
        final expandedChore = record.get<RecordModel?>('expand.chore');
        if (expandedChore != null) {
          chore = Chore.fromRecord(expandedChore);
        }
      } catch (_) {}

      return ChoreHistoryEntry(log: ChoreLog.fromRecord(record), chore: chore);
    }).toList();
  }

  /// Saves a completion. The server passes on the turn and ends the one-time
  /// assignee and snooze. Sending the same completion again changes nothing.
  Future<void> sendCompletion(
    PendingCompletion completion, {
    XFile? photoBefore,
    XFile? photoAfter,
  }) async {
    final logs = _pb.collection(Collections.choreLogs);
    final files = [
      for (final (field, photo) in [
        ('photo_before', photoBefore),
        ('photo_after', photoAfter),
      ])
        if (photo != null)
          http.MultipartFile.fromBytes(
            field,
            await photo.readAsBytes(),
            filename: photo.name,
          ),
    ];

    try {
      await logs.create(body: completion.toJson(), files: files);
    } on ClientException catch (e) {
      if (e.statusCode != 400) rethrow;
      // Refused because an earlier attempt did arrive?
      try {
        await logs.getOne(completion.id, fields: 'id');
      } catch (_) {
        throw e;
      }
    }
  }

  /// Puts a chore off until [day], or ends the snooze when null.
  Future<void> snoozeChore(String choreId, DateTime? day) async {
    await updateChore(choreId, {
      'snoozed_until': day == null ? '' : isoDay(day),
    });
  }

  Future<void> deleteLog(String logId) async {
    await _pb.collection(Collections.choreLogs).delete(logId);
  }

  // --------------------------------------------------------------------------
  // Users
  // --------------------------------------------------------------------------

  Future<List<AppUser>> fetchUsers() async {
    final records = await _pb
        .collection(Collections.users)
        .getFullList(sort: 'name');
    return records.map(AppUser.fromRecord).toList();
  }

  Future<AppUser> createUser({
    required String name,
    required String email,
    required String password,
    bool isAdmin = false,
    bool isCleaner = false,
  }) async {
    final record = await _pb
        .collection(Collections.users)
        .create(
          body: {
            'name': name,
            'email': email,
            'password': password,
            'passwordConfirm': password,
            'is_admin': isAdmin,
            'is_cleaner': isCleaner,
          },
        );
    return AppUser.fromRecord(record);
  }

  Future<void> updateUser(
    String id, {
    String? name,
    String? email,
    bool? isAdmin,
    bool? isCleaner,
    String? password,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (isAdmin != null) body['is_admin'] = isAdmin;
    if (isCleaner != null) body['is_cleaner'] = isCleaner;
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
      body['passwordConfirm'] = password;
    }
    await _pb.collection(Collections.users).update(id, body: body);
  }

  Future<void> deleteUser(String id) async {
    await _pb.collection(Collections.users).delete(id);
  }

  // --------------------------------------------------------------------------
  // Rooms / focus zones
  // --------------------------------------------------------------------------

  Future<List<Room>> fetchRooms() async {
    final records = await _pb
        .collection(Collections.rooms)
        .getFullList(sort: 'name');
    return records.map(Room.fromRecord).toList();
  }

  Future<Room> createRoom({required String name, String icon = ''}) async {
    final record = await _pb
        .collection(Collections.rooms)
        .create(body: {'name': name, 'icon': icon});
    return Room.fromRecord(record);
  }

  Future<void> updateRoom(
    String id, {
    required String name,
    String icon = '',
  }) async {
    await _pb
        .collection(Collections.rooms)
        .update(id, body: {'name': name, 'icon': icon});
  }

  Future<void> deleteRoom(String id) async {
    final chores = await fetchChoresForRoom(id);
    for (final chore in chores) {
      await updateChore(chore.id, {'room': ''});
    }
    await _pb.collection(Collections.rooms).delete(id);
  }

  Future<Room> duplicateRoomWithChores(Room room, String newName) async {
    final newRoom = await createRoom(name: newName, icon: room.icon);
    final chores = await fetchChoresForRoom(room.id);
    for (final chore in chores) {
      await createChore(choreCopyBody(chore, roomId: newRoom.id));
    }
    return newRoom;
  }

  Map<String, dynamic> choreCopyBody(Chore chore, {String? roomId}) {
    return {
      'title': chore.title,
      'description': chore.description,
      'interval_desired_days': chore.intervalDesiredDays,
      'interval_max_days': chore.intervalMaxDays,
      'interval_unit': chore.intervalUnit,
      'season': chore.season,
      'default_assignee': chore.defaultAssignee?.id ?? '',
      'onetimeonly_assignee': '',
      'cleaner_enabled': chore.cleanerEnabled,
      'season_spring_override': chore.seasonSpringOverride ?? 0,
      'season_summer_override': chore.seasonSummerOverride ?? 0,
      'season_autumn_override': chore.seasonAutumnOverride ?? 0,
      'season_winter_override': chore.seasonWinterOverride ?? 0,
      'room': roomId ?? chore.room?.id ?? '',
      'one_off': chore.oneOff,
      'due_date': chore.dueDate == null ? '' : isoDay(chore.dueDate!),
      'rotation': chore.rotation,
    };
  }
}
