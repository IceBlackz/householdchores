/// A completion waiting to be sent. The ID is chosen on the device, so sending
/// it twice can never create two completions.
class PendingCompletion {
  const PendingCompletion({
    required this.id,
    required this.choreId,
    required this.completedBy,
    required this.completedAt,
    this.notes = '',
  });

  final String id;
  final String choreId;
  final String completedBy;
  final DateTime completedAt;
  final String notes;

  factory PendingCompletion.fromJson(Map<String, dynamic> json) {
    return PendingCompletion(
      id: json['id'] as String,
      choreId: json['chore'] as String,
      completedBy: json['completed_by'] as String,
      completedAt: DateTime.parse(json['completed_at'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'chore': choreId,
    'completed_by': completedBy,
    'completed_at': completedAt.toUtc().toIso8601String(),
    'notes': notes,
  };
}
