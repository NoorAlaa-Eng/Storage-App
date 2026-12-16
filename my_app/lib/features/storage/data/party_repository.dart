import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../models/storage_party.dart';

abstract interface class PartyRepository {
  Future<List<StorageParty>> getParties({
    StoragePartyType? type,
    bool includeArchived = false,
  });

  Future<void> addParty(StorageParty party);

  Future<void> updateParty(StorageParty party);
}

class HivePartyRepository implements PartyRepository {
  const HivePartyRepository(this._box);

  final Box<String> _box;

  @override
  Future<List<StorageParty>> getParties({
    StoragePartyType? type,
    bool includeArchived = false,
  }) async {
    try {
      return _box.values
          .map(
            (value) => StorageParty.fromJson(
              jsonDecode(value) as Map<String, Object?>,
            ),
          )
          .where(
            (party) =>
                (type == null || party.type == type) &&
                (includeArchived || party.isActive),
          )
          .toList()
        ..sort(
          (left, right) =>
              left.name.toLowerCase().compareTo(right.name.toLowerCase()),
        );
    } on HiveError catch (error) {
      throw PartyPersistenceException(
        'Could not load suppliers and customers from local storage.',
        error,
      );
    }
  }

  @override
  Future<void> addParty(StorageParty party) async {
    if (_box.containsKey(party.id)) {
      throw StateError('A contact with this ID already exists.');
    }
    await _box.put(party.id, jsonEncode(party.toJson()));
  }

  @override
  Future<void> updateParty(StorageParty party) async {
    if (!_box.containsKey(party.id)) {
      throw StateError('Cannot update a contact that does not exist.');
    }
    await _box.put(party.id, jsonEncode(party.toJson()));
  }
}

class InMemoryPartyRepository implements PartyRepository {
  final Map<String, StorageParty> _parties = {};

  @override
  Future<List<StorageParty>> getParties({
    StoragePartyType? type,
    bool includeArchived = false,
  }) async =>
      _parties.values
          .where(
            (party) =>
                (type == null || party.type == type) &&
                (includeArchived || party.isActive),
          )
          .toList()
        ..sort(
          (left, right) =>
              left.name.toLowerCase().compareTo(right.name.toLowerCase()),
        );

  @override
  Future<void> addParty(StorageParty party) async {
    if (_parties.containsKey(party.id)) {
      throw StateError('A contact with this ID already exists.');
    }
    _parties[party.id] = party;
  }

  @override
  Future<void> updateParty(StorageParty party) async {
    if (!_parties.containsKey(party.id)) {
      throw StateError('Cannot update a contact that does not exist.');
    }
    _parties[party.id] = party;
  }
}

class PartyPersistenceException implements Exception {
  const PartyPersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => message;
}
