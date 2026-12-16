import 'package:uuid/uuid.dart';

class ActivityLogEntry {
  factory ActivityLogEntry({
    String? id,
    required String actor,
    required String action,
    required String entityType,
    required String entityId,
    required String summary,
    DateTime? occurredAt,
  }) {
    return ActivityLogEntry._(
      id: id ?? const Uuid().v4(),
      actor: actor.trim().isEmpty ? 'Local user' : actor.trim(),
      action: action.trim(),
      entityType: entityType.trim(),
      entityId: entityId.trim(),
      summary: summary.trim(),
      occurredAt: (occurredAt ?? DateTime.now()).toUtc(),
    );
  }

  const ActivityLogEntry._({
    required this.id,
    required this.actor,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.summary,
    required this.occurredAt,
  });

  factory ActivityLogEntry.fromJson(Map<String, Object?> json) {
    return ActivityLogEntry._(
      id: json['id'] as String,
      actor: json['actor'] as String,
      action: json['action'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String,
      summary: json['summary'] as String,
      occurredAt: DateTime.parse(json['occurredAt'] as String),
    );
  }

  final String id;
  final String actor;
  final String action;
  final String entityType;
  final String entityId;
  final String summary;
  final DateTime occurredAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'actor': actor,
    'action': action,
    'entityType': entityType,
    'entityId': entityId,
    'summary': summary,
    'occurredAt': occurredAt.toIso8601String(),
  };
}
