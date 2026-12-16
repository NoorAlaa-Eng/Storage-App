import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../models/storage_location.dart';

class StorageLocationsPage extends StatefulWidget {
  const StorageLocationsPage({
    super.key,
    required this.locations,
    required this.onAdd,
    required this.onUpdate,
    required this.onArchive,
    required this.onRestore,
    this.canManageLocations = true,
  });

  final List<StorageLocation> locations;
  final Future<void> Function(StorageLocation location) onAdd;
  final Future<void> Function(StorageLocation location) onUpdate;
  final Future<void> Function(String id) onArchive;
  final Future<void> Function(String id) onRestore;
  final bool canManageLocations;

  @override
  State<StorageLocationsPage> createState() => _StorageLocationsPageState();
}

class _StorageLocationsPageState extends State<StorageLocationsPage> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visibleLocations = widget.locations
        .where((location) => _showArchived || location.isActive)
        .toList();
    final warehouses =
        visibleLocations
            .where((location) => location.level == LocationLevel.warehouse)
            .toList()
          ..sort(
            (left, right) =>
                left.name.toLowerCase().compareTo(right.name.toLowerCase()),
          );
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Text(l10n.warehouseLocationsTitle, style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(l10n.warehouseLocationsSubtitle, style: textTheme.bodyMedium),
        const SizedBox(height: 14),
        Row(
          children: [
            if (widget.canManageLocations)
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('add-warehouse'),
                  onPressed: () => _addLocation(context),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addWarehouse),
                ),
              ),
            const SizedBox(width: 8),
            FilterChip(
              label: Text(l10n.archivedFilter),
              selected: _showArchived,
              onSelected: (value) => setState(() => _showArchived = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (warehouses.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                _showArchived ? l10n.noWarehousesYet : l10n.noActiveWarehouses,
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...warehouses.map(
            (warehouse) => _LocationNode(
              location: warehouse,
              locations: visibleLocations,
              onAddChild: (parent) => _addLocation(context, parent: parent),
              onEdit: (location) => _editLocation(context, location),
              onArchive: (location) => _archiveLocation(context, location),
              onRestore: widget.onRestore,
              canManageLocations: widget.canManageLocations,
            ),
          ),
      ],
    );
  }

  Future<void> _addLocation(
    BuildContext context, {
    StorageLocation? parent,
  }) async {
    late final LocationLevel level;
    if (parent == null) {
      level = LocationLevel.warehouse;
    } else {
      final childLevel = parent.level.childLevel;
      if (childLevel == null) return;
      level = childLevel;
    }
    final name = await _askForName(
      context,
      title: context.l10n.addLocationLevel(
        localizedLocationLevel(context.l10n, level).toLowerCase(),
      ),
      initialName: '',
    );
    if (name == null || !context.mounted) return;
    await widget.onAdd(
      StorageLocation(name: name, level: level, parentId: parent?.id),
    );
  }

  Future<void> _editLocation(
    BuildContext context,
    StorageLocation location,
  ) async {
    final name = await _askForName(
      context,
      title: context.l10n.editLocationLevel(
        localizedLocationLevel(context.l10n, location.level).toLowerCase(),
      ),
      initialName: location.name,
    );
    if (name == null || !context.mounted) return;
    await widget.onUpdate(
      location.copyWith(name: name, updatedAt: DateTime.now().toUtc()),
    );
  }

  Future<void> _archiveLocation(
    BuildContext context,
    StorageLocation location,
  ) async {
    final shouldArchive = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.archiveLocationTitle(location.name)),
        content: Text(context.l10n.archiveLocationMessage),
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
    if (shouldArchive == true) await widget.onArchive(location.id);
  }

  Future<String?> _askForName(
    BuildContext context, {
    required String title,
    required String initialName,
  }) async {
    return showDialog<String>(
      context: context,
      builder: (context) =>
          _LocationNameDialog(title: title, initialName: initialName),
    );
  }
}

class _LocationNameDialog extends StatefulWidget {
  const _LocationNameDialog({required this.title, required this.initialName});

  final String title;
  final String initialName;

  @override
  State<_LocationNameDialog> createState() => _LocationNameDialogState();
}

class _LocationNameDialogState extends State<_LocationNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('location-name-field'),
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.locationNameLabel),
          validator: (value) => value == null || value.trim().isEmpty
              ? l10n.locationNameRequired
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, _controller.text.trim());
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

class _LocationNode extends StatelessWidget {
  const _LocationNode({
    required this.location,
    required this.locations,
    required this.onAddChild,
    required this.onEdit,
    required this.onArchive,
    required this.onRestore,
    required this.canManageLocations,
  });

  final StorageLocation location;
  final List<StorageLocation> locations;
  final Future<void> Function(StorageLocation) onAddChild;
  final Future<void> Function(StorageLocation) onEdit;
  final Future<void> Function(StorageLocation) onArchive;
  final Future<void> Function(String id) onRestore;
  final bool canManageLocations;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final children =
        locations
            .where((candidate) => candidate.parentId == location.id)
            .toList()
          ..sort(
            (left, right) =>
                left.name.toLowerCase().compareTo(right.name.toLowerCase()),
          );
    final childLevel = location.level.childLevel;
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        key: PageStorageKey<String>('location-${location.id}'),
        leading: Icon(_iconFor(location.level), color: colors.primary),
        title: Text(
          location.name,
          style: location.isActive
              ? null
              : TextStyle(color: colors.onSurfaceVariant),
        ),
        subtitle: Text(
          '${localizedLocationLevel(l10n, location.level)}'
          '${location.isActive ? '' : ' · ${l10n.archivedTag}'}',
        ),
        trailing: canManageLocations
            ? PopupMenuButton<String>(
                key: ValueKey('location-actions-${location.id}'),
                tooltip: l10n.locationActionsTooltip,
                onSelected: (action) {
                  switch (action) {
                    case 'add':
                      unawaited(onAddChild(location));
                    case 'edit':
                      unawaited(onEdit(location));
                    case 'archive':
                      unawaited(onArchive(location));
                    case 'restore':
                      unawaited(onRestore(location.id));
                  }
                },
                itemBuilder: (context) => [
                  if (location.isActive && childLevel != null)
                    PopupMenuItem(
                      value: 'add',
                      child: Text(
                        context.l10n.addLocationLevel(
                          localizedLocationLevel(
                            context.l10n,
                            childLevel,
                          ).toLowerCase(),
                        ),
                      ),
                    ),
                  if (location.isActive)
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(context.l10n.editAction),
                    ),
                  if (location.isActive)
                    PopupMenuItem(
                      value: 'archive',
                      child: Text(context.l10n.archiveAction),
                    ),
                  if (!location.isActive)
                    PopupMenuItem(
                      value: 'restore',
                      child: Text(context.l10n.restoreAction),
                    ),
                ],
              )
            : null,
        children: children.isEmpty
            ? [
                ListTile(
                  dense: true,
                  title: Text(l10n.noChildLocations),
                  leading: const SizedBox(width: 24),
                ),
              ]
            : children
                  .map(
                    (child) => Padding(
                      padding: const EdgeInsetsDirectional.only(start: 14),
                      child: _LocationNode(
                        location: child,
                        locations: locations,
                        onAddChild: onAddChild,
                        onEdit: onEdit,
                        onArchive: onArchive,
                        onRestore: onRestore,
                        canManageLocations: canManageLocations,
                      ),
                    ),
                  )
                  .toList(),
      ),
    );
  }

  IconData _iconFor(LocationLevel level) => switch (level) {
    LocationLevel.warehouse => Icons.warehouse_outlined,
    LocationLevel.zone => Icons.grid_view_outlined,
    LocationLevel.aisle => Icons.view_week_outlined,
    LocationLevel.shelf => Icons.shelves,
    LocationLevel.bin => Icons.inventory_2_outlined,
  };
}
