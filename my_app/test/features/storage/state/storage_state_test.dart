import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/storage/models/storage_item.dart';
import 'package:my_app/features/storage/state/storage_controller.dart';

void main() {
  test('state filters by category and query, then sorts items', () {
    final olderItem = StorageItem(
      name: 'Tent',
      category: 'Tools',
      location: 'Garage',
      createdAt: DateTime.utc(2025),
    ).withCurrentStock(3);
    final newerItem = StorageItem(
      name: 'Apple box',
      category: 'Furniture',
      location: 'Attic',
      createdAt: DateTime.utc(2026),
    ).withCurrentStock(1);

    final newestFirst = StorageState(items: [olderItem, newerItem]);
    expect(newestFirst.filteredItems, [newerItem, olderItem]);
    expect(newestFirst.copyWith(query: 'garage').filteredItems, [olderItem]);
    expect(
      newestFirst.copyWith(sortOption: StorageSortOption.name).filteredItems,
      [newerItem, olderItem],
    );
    expect(
      newestFirst
          .copyWith(
            categoryFilter: 'Tools',
            sortOption: StorageSortOption.quantity,
          )
          .filteredItems,
      [olderItem],
    );
  });
}
