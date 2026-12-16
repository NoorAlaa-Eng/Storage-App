import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/storage/models/stock_batch_balance.dart';
import 'package:my_app/features/storage/models/storage_item.dart';
import 'package:my_app/features/storage/services/local_alert_service.dart';

void main() {
  test('dashboard alert counts include reorder and date-window boundaries', () {
    final today = DateTime.utc(2026, 12, 14);
    final lowStockItem = StorageItem(
      id: 'low',
      sku: 'LOW-1',
      name: 'Low stock',
      category: 'General',
      minStock: 2,
    ).withCurrentStock(2);
    final healthyItem = StorageItem(
      id: 'healthy',
      sku: 'OK-1',
      name: 'Healthy stock',
      category: 'General',
      minStock: 2,
    ).withCurrentStock(3);

    final counts = DashboardAlertCounts.calculate(
      items: [lowStockItem, healthyItem],
      batches: [
        _batch('soon', DateTime.utc(2027, 1, 13)),
        _batch('expired', DateTime.utc(2026, 12, 13)),
        _batch('beyond', DateTime.utc(2027, 1, 14)),
        _batch('empty', DateTime.utc(2026, 12, 14), quantity: 0),
        _batch('without-date', null),
      ],
      now: today,
    );

    expect(counts.lowStockItems, 1);
    expect(counts.expiringSoonBatches, 1);
    expect(counts.expiredBatches, 1);
  });

  test('notifications are disabled on web and unknown platforms', () {
    expect(
      LocalAlertService.supportsPlatform(
        platform: TargetPlatform.android,
        isWeb: false,
      ),
      isTrue,
    );
    expect(
      LocalAlertService.supportsPlatform(
        platform: TargetPlatform.windows,
        isWeb: false,
      ),
      isTrue,
    );
    expect(
      LocalAlertService.supportsPlatform(
        platform: TargetPlatform.android,
        isWeb: true,
      ),
      isFalse,
    );
    expect(
      LocalAlertService.supportsPlatform(
        platform: TargetPlatform.fuchsia,
        isWeb: false,
      ),
      isFalse,
    );
  });
}

StockBatchBalance _batch(String id, DateTime? expiryDate, {int quantity = 1}) =>
    StockBatchBalance(
      itemId: id,
      locationId: 'bin',
      batchNumber: id,
      expiryDate: expiryDate,
      receivedAt: DateTime.utc(2026),
      quantity: quantity,
    );
