import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:my_app/features/storage/data/party_repository.dart';
import 'package:my_app/features/storage/models/storage_party.dart';

void main() {
  test(
    'contacts persist, update, and archive without losing history',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'storehouse-parties-test-',
      );
      try {
        Hive.init(directory.path);
        final repository = HivePartyRepository(
          await Hive.openBox<String>('party_records'),
        );
        final supplier = StorageParty(
          type: StoragePartyType.supplier,
          name: ' North Supplies ',
          phone: '+1 555 0100',
          email: 'orders@example.com',
          address: '12 Warehouse Road',
          notes: 'Deliver before noon',
        );
        await repository.addParty(supplier);

        final loaded = (await repository.getParties()).single;
        expect(loaded.name, 'North Supplies');
        expect(loaded.phone, supplier.phone);
        expect(loaded.email, supplier.email);
        expect(
          StorageParty.fromJson(loaded.toJson()).toJson(),
          loaded.toJson(),
        );

        final updated = StorageParty(
          id: loaded.id,
          type: loaded.type,
          name: loaded.name,
          email: 'accounts@example.com',
          createdAt: loaded.createdAt,
          updatedAt: DateTime.utc(2026, 1, 2),
        );
        await repository.updateParty(updated);
        expect(
          (await repository.getParties()).single.email,
          'accounts@example.com',
        );

        await repository.updateParty(updated.copyWith(isActive: false));
        expect(await repository.getParties(), isEmpty);
        expect(
          (await repository.getParties(includeArchived: true)).single.isActive,
          isFalse,
        );
        expect(
          await repository.getParties(type: StoragePartyType.customer),
          isEmpty,
        );
      } finally {
        await Hive.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
