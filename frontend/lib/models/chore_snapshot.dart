import 'package:pocketbase/pocketbase.dart';
import 'chore.dart';

/// Everything the dashboard needs, as loaded from the server or the device.
class ChoreSnapshot {
  const ChoreSnapshot({
    required this.chores,
    required this.completions,
    this.records = const [],
  });

  final List<Chore> chores;

  /// Latest completion per chore ID. Chores never completed are absent.
  final Map<String, DateTime> completions;

  /// The chores as the server sent them, for saving on the device.
  final List<Map<String, dynamic>> records;

  factory ChoreSnapshot.fromRecords(
    List<RecordModel> records,
    Map<String, DateTime> completions,
  ) {
    return ChoreSnapshot(
      chores: records.map(Chore.fromRecord).toList(),
      completions: completions,
      records: records.map((record) => record.toJson()).toList(),
    );
  }

  factory ChoreSnapshot.fromJson(Map<String, dynamic> json) {
    final completions = json['completions'] as Map<String, dynamic>;
    return ChoreSnapshot.fromRecords(
      [
        for (final record in json['chores'] as List)
          RecordModel.fromJson(record as Map<String, dynamic>),
      ],
      {
        for (final entry in completions.entries)
          entry.key: DateTime.parse(entry.value as String),
      },
    );
  }

  Map<String, dynamic> toJson() => {
    'chores': records,
    'completions': {
      for (final entry in completions.entries)
        entry.key: entry.value.toUtc().toIso8601String(),
    },
  };
}
