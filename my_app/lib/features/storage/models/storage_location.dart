import 'package:uuid/uuid.dart';

enum LocationLevel { warehouse, zone, aisle, shelf, bin }

extension LocationLevelLabel on LocationLevel {
  String get label => switch (this) {
    LocationLevel.warehouse => 'Warehouse',
    LocationLevel.zone => 'Zone',
    LocationLevel.aisle => 'Aisle',
    LocationLevel.shelf => 'Shelf',
    LocationLevel.bin => 'Bin',
  };

  LocationLevel? get childLevel {
    final nextIndex = index + 1;
    return nextIndex < LocationLevel.values.length
        ? LocationLevel.values[nextIndex]
        : null;
  }
}

class StorageLocation {
  factory StorageLocation({
    String? id,
    required String name,
    required LocationLevel level,
    String? parentId,
    bool isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final now = DateTime.now().toUtc();
    final creationTime = createdAt ?? now;
    return StorageLocation._(
      id: id ?? const Uuid().v4(),
      name: name.trim(),
      level: level,
      parentId: parentId,
      isActive: isActive,
      createdAt: creationTime,
      updatedAt: updatedAt ?? creationTime,
    );
  }

  const StorageLocation._({
    required this.id,
    required this.name,
    required this.level,
    required this.parentId,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StorageLocation.fromJson(Map<String, Object?> json) {
    return StorageLocation._(
      id: json['id'] as String,
      name: json['name'] as String,
      level: LocationLevel.values.firstWhere(
        (level) => level.name == json['level'],
      ),
      parentId: json['parentId'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  final String id;
  final String name;
  final LocationLevel level;
  final String? parentId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  StorageLocation copyWith({
    String? name,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return StorageLocation._(
      id: id,
      name: name?.trim() ?? this.name,
      level: level,
      parentId: parentId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'level': level.name,
    'parentId': parentId,
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

String locationPath(StorageLocation location, Iterable<StorageLocation> all) {
  final locationsById = {for (final value in all) value.id: value};
  final segments = <String>[location.name];
  var current = location;
  while (current.parentId != null) {
    final parent = locationsById[current.parentId];
    if (parent == null) break;
    segments.insert(0, parent.name);
    current = parent;
  }
  return segments.join(' / ');
}
