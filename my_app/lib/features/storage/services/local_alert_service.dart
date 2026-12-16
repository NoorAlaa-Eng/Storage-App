import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/stock_batch_balance.dart';
import '../models/storage_item.dart';

final localAlertServiceProvider = Provider<LocalAlertService>((ref) {
  throw StateError('LocalAlertService must be provided at app startup.');
});

class DashboardAlertCounts {
  const DashboardAlertCounts({
    required this.lowStockItems,
    required this.expiringSoonBatches,
    required this.expiredBatches,
  });

  final int lowStockItems;
  final int expiringSoonBatches;
  final int expiredBatches;

  factory DashboardAlertCounts.calculate({
    required Iterable<StorageItem> items,
    required Iterable<StockBatchBalance> batches,
    DateTime? now,
    int expiringSoonDays = 30,
  }) {
    final today = now ?? DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final cutoff = todayOnly.add(Duration(days: expiringSoonDays));
    var expiringSoon = 0;
    var expired = 0;
    for (final batch in batches) {
      final expiry = batch.expiryDate;
      if (expiry == null || batch.quantity <= 0) continue;
      final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
      if (expiryDay.isBefore(todayOnly)) {
        expired++;
      } else if (!expiryDay.isAfter(cutoff)) {
        expiringSoon++;
      }
    }
    return DashboardAlertCounts(
      lowStockItems: items.where((item) => item.isLowStock).length,
      expiringSoonBatches: expiringSoon,
      expiredBatches: expired,
    );
  }
}

class LocalAlertService {
  LocalAlertService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  LocalAlertService.disabled()
    : _plugin = FlutterLocalNotificationsPlugin(),
      _enabled = false;

  static const lowStockNotificationId = 7001;
  static const expiryNotificationId = 7002;
  static const notificationChannelId = 'storehouse_inventory_alerts';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _enabled = true;
  bool _initialized = false;
  bool? _permissionGranted;
  String? _lowStockSignature;
  String? _expirySignature;

  static bool supportsPlatform({
    required TargetPlatform platform,
    required bool isWeb,
  }) =>
      !isWeb &&
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }.contains(platform);

  Future<void> initialize() async {
    if (!_enabled ||
        !supportsPlatform(platform: defaultTargetPlatform, isWeb: kIsWeb)) {
      _enabled = false;
      return;
    }

    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        linux: LinuxInitializationSettings(
          defaultActionName: 'Open Storehouse',
        ),
        windows: WindowsInitializationSettings(
          appName: 'Storehouse',
          appUserModelId: 'Storehouse.Inventory',
          guid: 'b6f93ec0-5731-4ca1-8804-b00c591a9484',
        ),
      ),
    );
    if (initialized != true) {
      throw StateError('Local notifications could not be initialized.');
    }
    _initialized = true;
  }

  Future<void> syncDashboardAlerts({
    required Iterable<StorageItem> items,
    required Iterable<StockBatchBalance> batches,
    DateTime? now,
    int expiringSoonDays = 30,
  }) async {
    if (!_enabled) return;
    if (!_initialized) {
      throw StateError('LocalAlertService.initialize must run first.');
    }

    final itemList = items.toList();
    final batchList = batches.toList();
    final counts = DashboardAlertCounts.calculate(
      items: itemList,
      batches: batchList,
      now: now,
      expiringSoonDays: expiringSoonDays,
    );
    final lowIds =
        itemList
            .where((item) => item.isLowStock)
            .map((item) => item.id)
            .toList()
          ..sort();
    final lowSignature = lowIds.join('|');

    final today = now ?? DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final cutoff = todayOnly.add(Duration(days: expiringSoonDays));
    final expiryIds =
        batchList
            .where((batch) {
              final expiry = batch.expiryDate;
              if (expiry == null || batch.quantity <= 0) return false;
              final day = DateTime(expiry.year, expiry.month, expiry.day);
              return day.isBefore(todayOnly) || !day.isAfter(cutoff);
            })
            .map(
              (batch) =>
                  '${batch.itemId}:${batch.batchNumber}:${batch.expiryDate}',
            )
            .toList()
          ..sort();
    final expirySignature = expiryIds.join('|');

    if (lowSignature != _lowStockSignature) {
      _lowStockSignature = lowSignature;
      if (lowIds.isEmpty) {
        await _plugin.cancel(id: lowStockNotificationId);
      } else if (await _requestPermissionIfNeeded()) {
        await _plugin.show(
          id: lowStockNotificationId,
          title: 'Low stock alert',
          body:
              '${counts.lowStockItems} item(s) are at or below reorder level.',
          notificationDetails: _notificationDetails,
        );
      }
    }

    if (expirySignature != _expirySignature) {
      _expirySignature = expirySignature;
      if (expiryIds.isEmpty) {
        await _plugin.cancel(id: expiryNotificationId);
      } else if (await _requestPermissionIfNeeded()) {
        final expiryText = [
          if (counts.expiringSoonBatches > 0)
            '${counts.expiringSoonBatches} expiring soon',
          if (counts.expiredBatches > 0) '${counts.expiredBatches} expired',
        ].join('; ');
        await _plugin.show(
          id: expiryNotificationId,
          title: 'Expiry alert',
          body: 'Stock batches need attention: $expiryText.',
          notificationDetails: _notificationDetails,
        );
      }
    }
  }

  NotificationDetails get _notificationDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      notificationChannelId,
      'Inventory alerts',
      channelDescription: 'Low stock and expiry warnings',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
    macOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
    linux: LinuxNotificationDetails(defaultActionName: 'Open Storehouse'),
    windows: WindowsNotificationDetails(),
  );

  Future<bool> _requestPermissionIfNeeded() async {
    final cachedPermission = _permissionGranted;
    if (cachedPermission != null) return cachedPermission;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      _permissionGranted =
          await android.requestNotificationsPermission() ?? false;
      return _permissionGranted!;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      _permissionGranted =
          await ios.requestPermissions(alert: true, sound: true) ?? false;
      return _permissionGranted!;
    }

    final macOS = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macOS != null) {
      _permissionGranted =
          await macOS.requestPermissions(alert: true, sound: true) ?? false;
      return _permissionGranted!;
    }

    _permissionGranted = true;
    return true;
  }
}
