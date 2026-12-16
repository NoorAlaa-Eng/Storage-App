import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/storage/models/storage_item.dart';

void main() {
  test('JSON round-trip preserves item details and value equality', () {
    final item = StorageItem(
      name: 'Camping tent',
      category: 'General',
      location: 'Garage shelf',
      notes: 'Blue bag',
      sku: 'tent-001',
      barcode: '1234567890',
      unitOfMeasure: UnitOfMeasure.carton,
      baseUnit: UnitOfMeasure.piece,
      conversionFactor: 24,
      costPrice: 3.5,
      sellingPrice: 5.25,
      minStock: 2,
      photoBase64: 'cGhvdG8=',
      createdAt: DateTime.utc(2025, 1, 2),
      updatedAt: DateTime.utc(2025, 1, 3),
    );

    final restored = StorageItem.fromJson(item.toJson());
    expect(item.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(item.sku, 'TENT-001');
    expect(restored, item);
    expect(restored.hashCode, item.hashCode);
    expect(restored.currentStock, 0);
    expect(item.toJson().containsKey('quantity'), isFalse);
    expect(item.isActive, isTrue);
  });

  test('empty SKU is generated and stock is applied as a read-only total', () {
    final item = StorageItem(
      sku: ' ',
      name: 'Box',
      category: 'General',
      location: 'Closet',
      costPrice: 2.5,
    );
    final stockedItem = item.withCurrentStock(4);

    expect(item.sku, startsWith('SKU-'));
    expect(stockedItem.currentStock, 4);
    expect(stockedItem.stockValue, 10);
    expect(stockedItem, isNot(item));
    expect(stockedItem.copyWith(name: 'Storage box').currentStock, 4);
    expect(() => item.withCurrentStock(-1), throwsArgumentError);
  });

  test('copyWith updates metadata and clears optional fields', () {
    final item = StorageItem(
      name: 'Camping tent',
      category: 'General',
      location: 'Garage shelf',
      barcode: '1234',
      minStock: 2,
      photoBase64: 'cGhvdG8=',
      createdAt: DateTime.utc(2025, 1, 2),
    );
    final updatedAt = DateTime.utc(2025, 2, 1);

    final updatedItem = item.copyWith(
      name: 'New tent',
      updatedAt: updatedAt,
      clearBarcode: true,
      clearMinStock: true,
      clearPhoto: true,
    );

    expect(updatedItem.id, item.id);
    expect(updatedItem.sku, item.sku);
    expect(updatedItem.name, 'New tent');
    expect(updatedItem.createdAt, item.createdAt);
    expect(updatedItem.updatedAt, updatedAt);
    expect(updatedItem.barcode, isNull);
    expect(updatedItem.minStock, isNull);
    expect(updatedItem.photoBase64, isNull);
    expect(updatedItem, isNot(item));
  });
}
