import 'package:uuid/uuid.dart';

class StockCountLine {
  const StockCountLine({
    required this.itemId,
    required this.locationId,
    required this.systemQuantity,
    this.countedQuantity,
  }) : assert(systemQuantity >= 0),
       assert(countedQuantity == null || countedQuantity >= 0);

  factory StockCountLine.fromJson(Map<String, Object?> json) {
    return StockCountLine(
      itemId: json['itemId'] as String,
      locationId: json['locationId'] as String,
      systemQuantity: (json['systemQuantity'] as num).toInt(),
      countedQuantity: (json['countedQuantity'] as num?)?.toInt(),
    );
  }

  final String itemId;
  final String locationId;
  final int systemQuantity;
  final int? countedQuantity;

  StockCountLine copyWith({int? countedQuantity, bool clearCount = false}) {
    if (countedQuantity != null && countedQuantity < 0) {
      throw ArgumentError.value(countedQuantity, 'countedQuantity');
    }
    return StockCountLine(
      itemId: itemId,
      locationId: locationId,
      systemQuantity: systemQuantity,
      countedQuantity: clearCount
          ? null
          : countedQuantity ?? this.countedQuantity,
    );
  }

  Map<String, Object?> toJson() => {
    'itemId': itemId,
    'locationId': locationId,
    'systemQuantity': systemQuantity,
    'countedQuantity': countedQuantity,
  };
}

class StockCountSession {
  factory StockCountSession({
    String? id,
    String? locationId,
    required Iterable<StockCountLine> lines,
    required String createdBy,
    int movementCountAtStart = 0,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return StockCountSession._(
      id: id ?? const Uuid().v4(),
      locationId: locationId,
      lines: List.unmodifiable(lines),
      createdBy: createdBy.trim().isEmpty ? 'Local user' : createdBy.trim(),
      movementCountAtStart: movementCountAtStart,
      createdAt: (createdAt ?? DateTime.now()).toUtc(),
      completedAt: completedAt?.toUtc(),
    );
  }

  const StockCountSession._({
    required this.id,
    required this.locationId,
    required this.lines,
    required this.createdBy,
    required this.movementCountAtStart,
    required this.createdAt,
    required this.completedAt,
  });

  factory StockCountSession.fromJson(Map<String, Object?> json) {
    return StockCountSession._(
      id: json['id'] as String,
      locationId: json['locationId'] as String?,
      lines: List.unmodifiable(
        (json['lines'] as List<Object?>).map(
          (line) => StockCountLine.fromJson(line as Map<String, Object?>),
        ),
      ),
      createdBy: json['createdBy'] as String,
      movementCountAtStart:
          (json['movementCountAtStart'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );
  }

  final String id;
  final String? locationId;
  final List<StockCountLine> lines;
  final String createdBy;
  final int movementCountAtStart;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;
  int get completedLineCount =>
      lines.where((line) => line.countedQuantity != null).length;

  StockCountSession copyWith({
    Iterable<StockCountLine>? lines,
    DateTime? completedAt,
  }) {
    return StockCountSession._(
      id: id,
      locationId: locationId,
      lines: List.unmodifiable(lines ?? this.lines),
      createdBy: createdBy,
      movementCountAtStart: movementCountAtStart,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'locationId': locationId,
    'lines': lines.map((line) => line.toJson()).toList(),
    'createdBy': createdBy,
    'movementCountAtStart': movementCountAtStart,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };
}
