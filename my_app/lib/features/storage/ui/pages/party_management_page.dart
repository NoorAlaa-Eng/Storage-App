import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../data/party_repository.dart';
import '../../models/storage_party.dart';
import '../../state/party_controller.dart';

class PartyManagementPage extends ConsumerStatefulWidget {
  const PartyManagementPage({super.key});

  @override
  ConsumerState<PartyManagementPage> createState() =>
      _PartyManagementPageState();
}

class _PartyManagementPageState extends ConsumerState<PartyManagementPage> {
  StoragePartyType _type = StoragePartyType.supplier;
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parties = ref.watch(partyControllerProvider);
    final typeLabel = localizedPartyType(l10n, _type).toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.suppliersCustomers),
        actions: [
          IconButton(
            tooltip: l10n.addParty(typeLabel),
            onPressed: () => _editParty(),
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ],
      ),
      body: parties.when(
        data: (allParties) {
          final visibleParties = allParties
              .where(
                (party) =>
                    party.type == _type && party.isActive == !_showArchived,
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              SegmentedButton<StoragePartyType>(
                segments: [
                  ButtonSegment(
                    value: StoragePartyType.supplier,
                    label: Text(l10n.suppliersPlural),
                    icon: const Icon(Icons.local_shipping_outlined),
                  ),
                  ButtonSegment(
                    value: StoragePartyType.customer,
                    label: Text(l10n.customersPlural),
                    icon: const Icon(Icons.people_outline),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) =>
                    setState(() => _type = selection.first),
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.activeFilter)),
                  ButtonSegment(value: true, label: Text(l10n.archivedFilter)),
                ],
                selected: {_showArchived},
                onSelectionChanged: (selection) =>
                    setState(() => _showArchived = selection.first),
              ),
              const SizedBox(height: 12),
              if (visibleParties.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          _type == StoragePartyType.supplier
                              ? Icons.local_shipping_outlined
                              : Icons.people_outline,
                          size: 40,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _showArchived
                              ? l10n.noArchivedParty(typeLabel)
                              : l10n.noPartyYet(typeLabel),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.partyAddContactHint,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final party in visibleParties)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          _type == StoragePartyType.supplier
                              ? Icons.local_shipping_outlined
                              : Icons.person_outline,
                        ),
                      ),
                      title: Text(party.name),
                      subtitle: _partyDetails(party),
                      isThreeLine: true,
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: l10n.editPartyTooltip(party.name),
                            onPressed: () => _editParty(party),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          if (_showArchived)
                            IconButton(
                              tooltip: l10n.restorePartyTooltip(party.name),
                              onPressed: () => _restoreParty(party),
                              icon: const Icon(Icons.unarchive_outlined),
                            )
                          else
                            IconButton(
                              tooltip: l10n.archivePartyTooltip(party.name),
                              onPressed: () => _archiveParty(party),
                              icon: const Icon(Icons.archive_outlined),
                            ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 44),
                const SizedBox(height: 12),
                Text(l10n.partiesLoadError),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => ref.invalidate(partyControllerProvider),
                  child: Text(l10n.tryAgain),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editParty(),
        icon: const Icon(Icons.add),
        label: Text(l10n.addParty(typeLabel)),
      ),
    );
  }

  Widget _partyDetails(StorageParty party) {
    final details = [
      if (party.phone != null) party.phone!,
      if (party.email != null) party.email!,
      if (party.address != null) party.address!,
    ];
    return Text(
      details.isEmpty ? context.l10n.noContactDetails : details.join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Future<void> _editParty([StorageParty? party]) async {
    final result = await showModalBottomSheet<StorageParty>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _PartyFormSheet(type: _type, party: party),
    );
    if (result == null || !mounted) return;
    try {
      await ref.read(partyControllerProvider.notifier).save(result);
    } on PartyPersistenceException catch (error) {
      if (mounted) _showMessage(error.message);
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  Future<void> _archiveParty(StorageParty party) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.archivePartyTitle(party.name)),
        content: Text(context.l10n.archivePartyMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.archiveAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(partyControllerProvider.notifier).archive(party);
    } on PartyPersistenceException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  Future<void> _restoreParty(StorageParty party) async {
    try {
      await ref
          .read(partyControllerProvider.notifier)
          .save(
            party.copyWith(isActive: true, updatedAt: DateTime.now().toUtc()),
          );
    } on PartyPersistenceException catch (error) {
      if (mounted) _showMessage(error.message);
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PartyFormSheet extends StatefulWidget {
  const _PartyFormSheet({required this.type, this.party});

  final StoragePartyType type;
  final StorageParty? party;

  @override
  State<_PartyFormSheet> createState() => _PartyFormSheetState();
}

class _PartyFormSheetState extends State<_PartyFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final party = widget.party;
    _nameController = TextEditingController(text: party?.name);
    _phoneController = TextEditingController(text: party?.phone);
    _emailController = TextEditingController(text: party?.email);
    _addressController = TextEditingController(text: party?.address);
    _notesController = TextEditingController(text: party?.notes);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final typeLabel = localizedPartyType(l10n, widget.type).toLowerCase();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.party == null
                    ? l10n.addParty(typeLabel)
                    : l10n.editParty(typeLabel),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('party-name'),
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.partyName),
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.partyNameRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('party-phone'),
                controller: _phoneController,
                decoration: InputDecoration(labelText: l10n.partyPhone),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('party-email'),
                controller: _emailController,
                decoration: InputDecoration(labelText: l10n.partyEmail),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isNotEmpty &&
                      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return l10n.partyEmailInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('party-address'),
                controller: _addressController,
                decoration: InputDecoration(labelText: l10n.partyAddress),
                minLines: 1,
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('party-notes'),
                controller: _notesController,
                decoration: InputDecoration(labelText: l10n.partyNotes),
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('save-party'),
                onPressed: _save,
                child: Text(
                  widget.party == null ? l10n.saveContact : l10n.saveChanges,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final previous = widget.party;
    Navigator.of(context).pop(
      StorageParty(
        id: previous?.id,
        type: previous?.type ?? widget.type,
        name: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        address: _addressController.text,
        notes: _notesController.text,
        isActive: previous?.isActive ?? true,
        createdAt: previous?.createdAt,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }
}
