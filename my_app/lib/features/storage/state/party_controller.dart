import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/activity_log_repository.dart';
import '../data/party_repository.dart';
import '../models/activity_log_entry.dart';
import '../models/storage_party.dart';

final partyRepositoryProvider = Provider<PartyRepository>((ref) {
  throw StateError('PartyRepository must be provided at app startup.');
});

final partyControllerProvider =
    AsyncNotifierProvider<PartyController, List<StorageParty>>(
      PartyController.new,
    );

class PartyController extends AsyncNotifier<List<StorageParty>> {
  @override
  Future<List<StorageParty>> build() =>
      ref.watch(partyRepositoryProvider).getParties(includeArchived: true);

  Future<void> save(StorageParty party) async {
    final repository = ref.read(partyRepositoryProvider);
    final existing = (await repository.getParties(
      includeArchived: true,
    )).any((storedParty) => storedParty.id == party.id);
    if (existing == true) {
      await repository.updateParty(
        party.copyWith(updatedAt: DateTime.now().toUtc()),
      );
    } else {
      await repository.addParty(party);
    }
    await ref
        .read(activityLogRepositoryProvider)
        .record(
          ActivityLogEntry(
            actor: ref.read(currentActorProvider),
            action: existing ? 'Edited contact' : 'Added contact',
            entityType: 'Supplier/customer',
            entityId: party.id,
            summary:
                '${existing ? 'Updated' : 'Added'} ${party.type.label.toLowerCase()} '
                '${party.name}.',
          ),
        );
    state = AsyncData(await repository.getParties(includeArchived: true));
  }

  Future<void> archive(StorageParty party) async {
    final repository = ref.read(partyRepositoryProvider);
    await repository.updateParty(
      party.copyWith(isActive: false, updatedAt: DateTime.now().toUtc()),
    );
    await ref
        .read(activityLogRepositoryProvider)
        .record(
          ActivityLogEntry(
            actor: ref.read(currentActorProvider),
            action: 'Archived contact',
            entityType: 'Supplier/customer',
            entityId: party.id,
            summary:
                'Archived ${party.type.label.toLowerCase()} ${party.name}.',
          ),
        );
    state = AsyncData(await repository.getParties(includeArchived: true));
  }
}
