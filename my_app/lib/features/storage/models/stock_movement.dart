import 'package:uuid/uuid.dart';

import 'storage_item.dart';

enum StockMovementType {
  openingBalance,
  inStock,
  outStock,
  transfer,
  adjustment,
}

const stockAdjustmentReasons = [
  'damaged',
  'expired',
  'lost',
  'found',
  'count correction',
];

extension StockMovementTypeLabel on StockMovementType {
  String get label => switch (this) {
    StockMovementType.openingBalance => 'Opening balance',
    StockMovementType.inStock => 'IN',
    StockMovementType.outStock => 'OUT',
    StockMovementType.transfer => 'TRANSFER',
    StockMovementType.adjustment => 'ADJUSTMENT',
  };
}

class StockMovement {
  factory StockMovement({
    String? id,
    required String itemId,
    String? locationId,
    String? fromLocationId,
    String? toLocationId,
    required StockMovementType type,
    required int quantity,
    required UnitOfMeasure unit,
    required String reason,
    String? referenceNumber,
    String? supplierCustomer,
    String? partyId,
    String? batchNumber,
    DateTime? batchReceivedAt,
    DateTime? expiryDate,
    String? note,
    String createdBy = 'Local user',
    DateTime? createdAt,
  }) {
    if (quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Must be greater than 0.',
      );
    }
    final legacyLocationId = locationId;
    return StockMovement._(
      id: id ?? const Uuid().v4(),
      itemId: itemId,
      fromLocationId:
          fromLocationId ??
          (type == StockMovementType.outStock ? legacyLocationId : null),
      toLocationId:
          toLocationId ??
          (type == StockMovementType.outStock ? null : legacyLocationId),
      type: type,
      quantity: quantity,
      unit: unit,
      reason: reason.trim(),
      referenceNumber: _normalizeOptional(referenceNumber),
      supplierCustomer: _normalizeOptional(supplierCustomer),
      partyId: _normalizeOptional(partyId),
      batchNumber: _normalizeOptional(batchNumber),
      batchReceivedAt: batchReceivedAt?.toUtc(),
      expiryDate: expiryDate == null
          ? null
          : DateTime.utc(expiryDate.year, expiryDate.month, expiryDate.day),
      note: _normalizeOptional(note),
      createdBy: createdBy.trim().isEmpty ? 'Local user' : createdBy.trim(),
      createdAt: createdAt ?? DateTime.now().toUtc(),
    );
  }

  const StockMovement._({
    required this.id,
    required this.itemId,
    required this.fromLocationId,
    required this.toLocationId,
    required this.type,
    required this.quantity,
    required this.unit,
    required this.reason,
    required this.referenceNumber,
    required this.supplierCustomer,
    required this.partyId,
    required this.batchNumber,
    required this.batchReceivedAt,
    required this.expiryDate,
    required this.note,
    required this.createdBy,
    required this.createdAt,
  });

  factory StockMovement.fromJson(Map<String, Object?> json) {
    final type = StockMovementType.values.firstWhere(
      (type) => type.name == json['type'],
    );
    final legacyLocationId = json['locationId'] as String?;
    return StockMovement._(
      id: json['id'] as String,
      itemId: json['itemId'] as String,
      fromLocationId:
          json['fromLocationId'] as String? ??
          (type == StockMovementType.outStock ? legacyLocationId : null),
      toLocationId:
          json['toLocationId'] as String? ??
          (type == StockMovementType.outStock ? null : legacyLocationId),
      type: type,
      quantity: (json['quantity'] as num).toInt(),
      unit: UnitOfMeasure.values.firstWhere(
        (unit) => unit.name == json['unit'],
      ),
      reason: json['reason'] as String,
      referenceNumber: json['referenceNumber'] as String?,
      supplierCustomer: json['supplierCustomer'] as String?,
      partyId: json['partyId'] as String?,
      batchNumber: json['batchNumber'] as String?,
      batchReceivedAt: json['batchReceivedAt'] == null
          ? null
          : DateTime.parse(json['batchReceivedAt'] as String),
      expiryDate: json['expiryDate'] == null
          ? null
          : DateTime.parse(json['expiryDate'] as String),
      note: json['note'] as String?,
      createdBy: json['createdBy'] as String? ?? 'Local user',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String itemId;
  final String? fromLocationId;
  final String? toLocationId;
  final StockMovementType type;
  final int quantity;
  final UnitOfMeasure unit;
  final String reason;
  final String? referenceNumber;
  final String? supplierCustomer;
  final String? partyId;
  final String? batchNumber;
  final DateTime? batchReceivedAt;
  final DateTime? expiryDate;
  final String? note;
  final String createdBy;
  final DateTime createdAt;

  String? get locationId => fromLocationId ?? toLocationId;

  int get signedQuantity {
    if (type == StockMovementType.transfer) return 0;
    if (type == StockMovementType.adjustment && fromLocationId != null) {
      return -quantity;
    }
    if (type == StockMovementType.outStock) return -quantity;
    return quantity;
  }

  int quantityAt(String locationId) {
    if (fromLocationId == locationId) {
      return type == StockMovementType.transfer ||
              type == StockMovementType.outStock ||
              (type == StockMovementType.adjustment && toLocationId == null)
          ? -quantity
          : 0;
    }
    if (toLocationId == locationId) return quantity;
    return 0;
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 3,
    'id': id,
    'itemId': itemId,
    'fromLocationId': fromLocationId,
    'toLocationId': toLocationId,
    'type': type.name,
    'quantity': quantity,
    'unit': unit.name,
    'reason': reason,
    'referenceNumber': referenceNumber,
    'supplierCustomer': supplierCustomer,
    'partyId': partyId,
    'batchNumber': batchNumber,
    'batchReceivedAt': batchReceivedAt?.toIso8601String(),
    'expiryDate': expiryDate?.toIso8601String(),
    'note': note,
    'createdBy': createdBy,
    'createdAt': createdAt.toIso8601String(),
  };
}

String? _normalizeOptional(String? value) {
  final normalized = value?.trim() ?? '';
  return normalized.isEmpty ? null : normalized;
}
