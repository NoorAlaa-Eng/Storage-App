import 'package:uuid/uuid.dart';

enum StoragePartyType { supplier, customer }

extension StoragePartyTypeLabel on StoragePartyType {
  String get label => switch (this) {
    StoragePartyType.supplier => 'Supplier',
    StoragePartyType.customer => 'Customer',
  };
}

class StorageParty {
  factory StorageParty({
    String? id,
    required StoragePartyType type,
    required String name,
    String? phone,
    String? email,
    String? address,
    String? notes,
    bool isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Name cannot be empty.');
    }
    return StorageParty._(
      id: id ?? const Uuid().v4(),
      type: type,
      name: normalizedName,
      phone: _normalizeOptional(phone),
      email: _normalizeOptional(email),
      address: _normalizeOptional(address),
      notes: _normalizeOptional(notes),
      isActive: isActive,
      createdAt: createdAt ?? DateTime.now().toUtc(),
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
    );
  }

  const StorageParty._({
    required this.id,
    required this.type,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.notes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StorageParty.fromJson(Map<String, Object?> json) => StorageParty._(
    id: json['id'] as String,
    type: StoragePartyType.values.firstWhere(
      (type) => type.name == json['type'],
    ),
    name: json['name'] as String,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    address: json['address'] as String?,
    notes: json['notes'] as String?,
    isActive: json['isActive'] as bool? ?? true,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  final String id;
  final StoragePartyType type;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  StorageParty copyWith({
    String? name,
    String? phone,
    String? email,
    String? address,
    String? notes,
    bool? isActive,
    DateTime? updatedAt,
  }) => StorageParty._(
    id: id,
    type: type,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    address: address ?? this.address,
    notes: notes ?? this.notes,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'id': id,
    'type': type.name,
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'notes': notes,
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

String? _normalizeOptional(String? value) {
  final normalized = value?.trim() ?? '';
  return normalized.isEmpty ? null : normalized;
}
