import 'package:uuid/uuid.dart';

enum UnitOfMeasure { piece, box, carton, pallet, kilogram, liter }

extension UnitOfMeasureLabel on UnitOfMeasure {
  String get label => switch (this) {
    UnitOfMeasure.piece => 'Piece',
    UnitOfMeasure.box => 'Box',
    UnitOfMeasure.carton => 'Carton',
    UnitOfMeasure.pallet => 'Pallet',
    UnitOfMeasure.kilogram => 'Kilogram (kg)',
    UnitOfMeasure.liter => 'Liter (L)',
  };
}

class StorageItem {
  factory StorageItem({
    String? id,
    String? sku,
    String? barcode,
    required String name,
    required String category,
    String location = '',
    String? defaultLocationId,
    String notes = '',
    UnitOfMeasure unitOfMeasure = UnitOfMeasure.piece,
    UnitOfMeasure baseUnit = UnitOfMeasure.piece,
    double conversionFactor = 1,
    double costPrice = 0,
    double sellingPrice = 0,
    int? minStock,
    String? photoBase64,
    bool isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final itemId = id ?? const Uuid().v4();
    final now = DateTime.now().toUtc();
    final creationTime = createdAt ?? now;
    return StorageItem._(
      id: itemId,
      sku: _normalizeSku(sku, itemId),
      barcode: _normalizeOptional(barcode),
      name: name,
      category: category,
      location: location,
      defaultLocationId: defaultLocationId,
      notes: notes,
      unitOfMeasure: unitOfMeasure,
      baseUnit: baseUnit,
      conversionFactor: conversionFactor,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      minStock: minStock,
      photoBase64: photoBase64,
      isActive: isActive,
      createdAt: creationTime,
      updatedAt: updatedAt ?? creationTime,
      stockByLocation: const {},
      locationPaths: const {},
      currentStock: 0,
    );
  }

  const StorageItem._({
    required this.id,
    required this.sku,
    required this.barcode,
    required this.name,
    required this.category,
    required this.location,
    required this.defaultLocationId,
    required this.notes,
    required this.unitOfMeasure,
    required this.baseUnit,
    required this.conversionFactor,
    required this.costPrice,
    required this.sellingPrice,
    required this.minStock,
    required this.photoBase64,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.stockByLocation,
    required this.locationPaths,
    required this.currentStock,
  });

  factory StorageItem.fromJson(Map<String, Object?> json) {
    final id = json['id'] as String;
    return StorageItem._(
      id: id,
      sku: _normalizeSku(json['sku'] as String?, id),
      barcode: _normalizeOptional(json['barcode'] as String?),
      name: json['name'] as String,
      category: json['category'] as String,
      location: json['location'] as String? ?? '',
      defaultLocationId: json['defaultLocationId'] as String?,
      notes: json['notes'] as String? ?? '',
      unitOfMeasure: _unitFromJson(json['unitOfMeasure']),
      baseUnit: _unitFromJson(json['baseUnit']),
      conversionFactor: (json['conversionFactor'] as num?)?.toDouble() ?? 1,
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0,
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0,
      minStock: json['minStock'] as int? ?? json['lowStockThreshold'] as int?,
      photoBase64: json['photoBase64'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      stockByLocation: const {},
      locationPaths: const {},
      currentStock: 0,
    );
  }

  final String id;
  final String sku;
  final String? barcode;
  final String name;
  final String category;
  // Display-only path; stock location is sourced from movement records.
  final String location;
  final String? defaultLocationId;
  final String notes;
  final UnitOfMeasure unitOfMeasure;
  final UnitOfMeasure baseUnit;
  final double conversionFactor;
  final double costPrice;
  final double sellingPrice;
  final int? minStock;
  final String? photoBase64;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Map<String, int> stockByLocation;
  final Map<String, String> locationPaths;
  final int currentStock;

  bool get isLowStock => minStock != null && currentStock <= minStock!;

  double get stockValue => currentStock * costPrice;

  StorageItem withCurrentStock(int quantity) {
    if (quantity < 0) throw ArgumentError.value(quantity, 'quantity');
    return StorageItem._(
      id: id,
      sku: sku,
      barcode: barcode,
      name: name,
      category: category,
      location: location,
      defaultLocationId: defaultLocationId,
      notes: notes,
      unitOfMeasure: unitOfMeasure,
      baseUnit: baseUnit,
      conversionFactor: conversionFactor,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      minStock: minStock,
      photoBase64: photoBase64,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
      stockByLocation: const {},
      locationPaths: const {},
      currentStock: quantity,
    );
  }

  StorageItem withLocationStock({
    required Map<String, int> stock,
    required Map<String, String> paths,
  }) {
    final visibleStock = Map<String, int>.from(stock)
      ..removeWhere((id, quantity) => quantity == 0 && id != defaultLocationId);
    final visibleLocations = visibleStock.entries
        .where((entry) => entry.value > 0)
        .map((entry) => paths[entry.key] ?? entry.key)
        .toList();
    final defaultPath = defaultLocationId == null
        ? null
        : paths[defaultLocationId];
    return StorageItem._(
      id: id,
      sku: sku,
      barcode: barcode,
      name: name,
      category: category,
      location: visibleLocations.isEmpty
          ? defaultPath ?? 'No stock location'
          : visibleLocations.join(', '),
      defaultLocationId: defaultLocationId,
      notes: notes,
      unitOfMeasure: unitOfMeasure,
      baseUnit: baseUnit,
      conversionFactor: conversionFactor,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      minStock: minStock,
      photoBase64: photoBase64,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
      stockByLocation: Map.unmodifiable(visibleStock),
      locationPaths: Map.unmodifiable(paths),
      currentStock: visibleStock.values.fold(
        0,
        (total, amount) => total + amount,
      ),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'schemaVersion': 3,
      'id': id,
      'sku': sku,
      'barcode': barcode,
      'name': name,
      'category': category,
      'defaultLocationId': defaultLocationId,
      'notes': notes,
      'unitOfMeasure': unitOfMeasure.name,
      'baseUnit': baseUnit.name,
      'conversionFactor': conversionFactor,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'minStock': minStock,
      'photoBase64': photoBase64,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  StorageItem copyWith({
    String? sku,
    String? barcode,
    bool clearBarcode = false,
    String? name,
    String? category,
    String? location,
    String? defaultLocationId,
    bool clearDefaultLocation = false,
    String? notes,
    UnitOfMeasure? unitOfMeasure,
    UnitOfMeasure? baseUnit,
    double? conversionFactor,
    double? costPrice,
    double? sellingPrice,
    int? minStock,
    bool clearMinStock = false,
    String? photoBase64,
    bool clearPhoto = false,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StorageItem._(
      id: id,
      sku: sku == null ? this.sku : _normalizeSku(sku, id),
      barcode: clearBarcode
          ? null
          : _normalizeOptional(barcode ?? this.barcode),
      name: name ?? this.name,
      category: category ?? this.category,
      location: location ?? this.location,
      defaultLocationId: clearDefaultLocation
          ? null
          : defaultLocationId ?? this.defaultLocationId,
      notes: notes ?? this.notes,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      baseUnit: baseUnit ?? this.baseUnit,
      conversionFactor: conversionFactor ?? this.conversionFactor,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      minStock: clearMinStock ? null : minStock ?? this.minStock,
      photoBase64: clearPhoto ? null : photoBase64 ?? this.photoBase64,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      stockByLocation: stockByLocation,
      locationPaths: locationPaths,
      currentStock: currentStock,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is StorageItem &&
            id == other.id &&
            sku == other.sku &&
            barcode == other.barcode &&
            name == other.name &&
            category == other.category &&
            defaultLocationId == other.defaultLocationId &&
            notes == other.notes &&
            unitOfMeasure == other.unitOfMeasure &&
            baseUnit == other.baseUnit &&
            conversionFactor == other.conversionFactor &&
            costPrice == other.costPrice &&
            sellingPrice == other.sellingPrice &&
            minStock == other.minStock &&
            photoBase64 == other.photoBase64 &&
            isActive == other.isActive &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt &&
            _mapEquals(stockByLocation, other.stockByLocation) &&
            _mapEquals(locationPaths, other.locationPaths) &&
            currentStock == other.currentStock;
  }

  @override
  int get hashCode => Object.hash(
    id,
    sku,
    barcode,
    name,
    category,
    defaultLocationId,
    notes,
    unitOfMeasure,
    baseUnit,
    conversionFactor,
    costPrice,
    sellingPrice,
    minStock,
    photoBase64,
    isActive,
    createdAt,
    updatedAt,
    Object.hashAll(
      stockByLocation.entries
          .map((entry) => Object.hash(entry.key, entry.value))
          .toList()
        ..sort(),
    ),
    Object.hashAll(
      locationPaths.entries
          .map((entry) => Object.hash(entry.key, entry.value))
          .toList()
        ..sort(),
    ),
    currentStock,
  );
}

bool _mapEquals<K, V>(Map<K, V> left, Map<K, V> right) {
  if (identical(left, right)) return true;
  if (left.length != right.length) return false;
  return left.entries.every((entry) => right[entry.key] == entry.value);
}

UnitOfMeasure _unitFromJson(Object? value) {
  return UnitOfMeasure.values.firstWhere(
    (unit) => unit.name == value,
    orElse: () => UnitOfMeasure.piece,
  );
}

String _normalizeSku(String? sku, String id) {
  final normalized = sku?.trim().toUpperCase() ?? '';
  if (normalized.isNotEmpty) return normalized;
  final compactId = id.replaceAll('-', '').toUpperCase();
  final skuSuffix = compactId.length > 12
      ? compactId.substring(0, 12)
      : compactId;
  return 'SKU-$skuSuffix';
}

String? _normalizeOptional(String? value) {
  final normalized = value?.trim() ?? '';
  return normalized.isEmpty ? null : normalized;
}
