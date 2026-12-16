import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../models/activity_log_entry.dart';

final currentActorProvider = Provider<String>((ref) => 'Local user');

abstract interface class ActivityLogRepository {
  Future<List<ActivityLogEntry>> getEntries();

  Future<void> record(ActivityLogEntry entry);
}

final activityLogRepositoryProvider = Provider<ActivityLogRepository>(
  (ref) => InMemoryActivityLogRepository(),
);

class HiveActivityLogRepository implements ActivityLogRepository {
  const HiveActivityLogRepository(this._box);

  final Box<String> _box;

  @override
  Future<List<ActivityLogEntry>> getEntries() async {
    try {
      return _box.values
          .map(
            (value) => ActivityLogEntry.fromJson(
              jsonDecode(value) as Map<String, Object?>,
            ),
          )
          .toList()
        ..sort((left, right) => right.occurredAt.compareTo(left.occurredAt));
    } on HiveError catch (error) {
      throw ActivityLogPersistenceException(
        'Could not load the activity log.',
        error,
      );
    } on FileSystemException catch (error) {
      throw ActivityLogPersistenceException(
        'Could not access the activity log.',
        error,
      );
    }
  }

  @override
  Future<void> record(ActivityLogEntry entry) async {
    try {
      await _box.put(entry.id, jsonEncode(entry.toJson()));
    } on HiveError catch (error) {
      throw ActivityLogPersistenceException(
        'Could not record this activity.',
        error,
      );
    } on FileSystemException catch (error) {
      throw ActivityLogPersistenceException(
        'Could not access the activity log.',
        error,
      );
    }
  }
}

class InMemoryActivityLogRepository implements ActivityLogRepository {
  final List<ActivityLogEntry> _entries = [];

  @override
  Future<List<ActivityLogEntry>> getEntries() async =>
      List.of(_entries)
        ..sort((left, right) => right.occurredAt.compareTo(left.occurredAt));

  @override
  Future<void> record(ActivityLogEntry entry) async {
    _entries.add(entry);
  }
}

class ActivityLogPersistenceException implements Exception {
  const ActivityLogPersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => message;
}
