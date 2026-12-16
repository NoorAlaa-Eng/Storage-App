import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SyncStatus { idle, offline, synced, conflict }

class SyncChanges {
  const SyncChanges({
    this.entities = const <Map<String, Object?>>[],
    this.deletedIds = const <String, String>{},
  });

  final List<Map<String, Object?>> entities;
  final Map<String, String> deletedIds;

  bool get isEmpty => entities.isEmpty && deletedIds.isEmpty;
}

class SyncResult {
  const SyncResult({
    required this.status,
    required this.localChanges,
    this.remoteChanges = const SyncChanges(),
  });

  final SyncStatus status;
  final SyncChanges localChanges;
  final SyncChanges remoteChanges;
}

abstract interface class SyncRepository {
  Future<SyncStatus> getStatus();

  Future<SyncResult> push(SyncChanges changes);

  Future<SyncChanges> pull({DateTime? since});
}

final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => const DisabledSyncRepository(),
);

class DisabledSyncRepository implements SyncRepository {
  const DisabledSyncRepository();

  @override
  Future<SyncStatus> getStatus() async => SyncStatus.offline;

  @override
  Future<SyncResult> push(SyncChanges changes) async =>
      SyncResult(status: SyncStatus.offline, localChanges: changes);

  @override
  Future<SyncChanges> pull({DateTime? since}) async => const SyncChanges();
}
