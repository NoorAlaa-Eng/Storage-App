import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/core/data/sync_repository.dart';

void main() {
  test(
    'disabled sync repository stays offline without mutating queued changes',
    () async {
      const repository = DisabledSyncRepository();
      const changes = SyncChanges(
        entities: [
          {'id': 'item-1', 'name': 'Tape'},
        ],
        deletedIds: {'item-2': 'Item'},
      );

      expect(await repository.getStatus(), SyncStatus.offline);
      expect((await repository.pull()).isEmpty, isTrue);

      final result = await repository.push(changes);
      expect(result.status, SyncStatus.offline);
      expect(result.localChanges, same(changes));
    },
  );

  test(
    'sync changes are reported empty only when entities and tombstones are empty',
    () {
      expect(const SyncChanges().isEmpty, isTrue);
      expect(
        const SyncChanges(
          entities: [
            {'id': 'movement-1'},
          ],
        ).isEmpty,
        isFalse,
      );
      expect(
        const SyncChanges(deletedIds: {'item-1': 'Item'}).isEmpty,
        isFalse,
      );
    },
  );
}
