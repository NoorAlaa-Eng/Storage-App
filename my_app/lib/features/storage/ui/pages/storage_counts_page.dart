import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../data/storage_repository.dart';
import '../../models/stock_count_session.dart';
import '../../models/storage_location.dart';

class StorageCountsPage extends StatelessWidget {
  const StorageCountsPage({
    super.key,
    required this.sessions,
    required this.locations,
    required this.onStart,
    required this.onOpen,
    this.canManageCounts = true,
  });

  final List<StockCountSession> sessions;
  final List<StorageLocation> locations;
  final Future<StockCountSession> Function(String? locationId) onStart;
  final ValueChanged<StockCountSession> onOpen;
  final bool canManageCounts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeLocations = locations.where((location) => location.isActive);
    final locationNames = {
      for (final location in locations)
        location.id: locationPath(location, locations),
    };
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      key: const Key('stock-counts-list'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(l10n.stockCountsTitle, style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(l10n.stockCountsSubtitle, style: textTheme.bodyMedium),
        const SizedBox(height: 16),
        if (canManageCounts) ...[
          FilledButton.icon(
            key: const Key('start-stock-count'),
            onPressed: () => _startCount(context, activeLocations.toList()),
            icon: const Icon(Icons.playlist_add_check),
            label: Text(l10n.startStockCount),
          ),
          const SizedBox(height: 20),
        ],
        Text(l10n.countHistory, style: textTheme.titleLarge),
        const SizedBox(height: 8),
        if (sessions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(l10n.noStockCountsYet),
            ),
          )
        else
          for (final session in sessions)
            Card(
              child: ListTile(
                leading: Icon(
                  session.isCompleted
                      ? Icons.task_alt
                      : Icons.pending_actions_outlined,
                ),
                title: Text(
                  session.locationId == null
                      ? l10n.entireWarehouse
                      : locationNames[session.locationId] ??
                            l10n.archivedLocation,
                ),
                subtitle: Text(
                  '${session.createdAt.toLocal()} · '
                  '${l10n.countProgress(session.completedLineCount, session.lines.length)}'
                  ' · ${session.isCompleted ? l10n.countCompleted : l10n.countInProgress}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(session),
              ),
            ),
      ],
    );
  }

  Future<void> _startCount(
    BuildContext context,
    List<StorageLocation> activeLocations,
  ) async {
    if (!activeLocations.any(
      (location) => location.level == LocationLevel.bin,
    )) {
      _showMessage(context, context.l10n.createActiveBinBeforeCounting);
      return;
    }
    const allLocationsChoice = '__all_locations__';
    final selection = await showDialog<String>(
      context: context,
      builder: (context) => _StartCountDialog(
        locations: activeLocations,
        allLocationsChoice: allLocationsChoice,
      ),
    );
    if (selection == null || !context.mounted) return;
    final scopeId = selection == allLocationsChoice ? null : selection;
    try {
      final session = await onStart(scopeId);
      if (context.mounted) onOpen(session);
    } on StateError catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } on StoragePersistenceException catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    }
  }
}

class _StartCountDialog extends StatefulWidget {
  const _StartCountDialog({
    required this.locations,
    required this.allLocationsChoice,
  });

  final List<StorageLocation> locations;
  final String allLocationsChoice;

  @override
  State<_StartCountDialog> createState() => _StartCountDialogState();
}

class _StartCountDialogState extends State<_StartCountDialog> {
  late String _selected = widget.allLocationsChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sortedLocations = widget.locations.toList()
      ..sort(
        (left, right) => locationPath(
          left,
          widget.locations,
        ).compareTo(locationPath(right, widget.locations)),
      );
    return AlertDialog(
      title: Text(l10n.startStockCount),
      content: DropdownButtonFormField<String>(
        key: const Key('stock-count-scope'),
        isExpanded: true,
        initialValue: _selected,
        decoration: InputDecoration(labelText: l10n.countScope),
        items: [
          DropdownMenuItem(
            value: '__all_locations__',
            child: Text(l10n.entireWarehouse),
          ),
          for (final location in sortedLocations)
            DropdownMenuItem(
              value: location.id,
              child: Text(
                locationPath(location, widget.locations),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (value) {
          if (value != null) setState(() => _selected = value);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirm-start-stock-count'),
          onPressed: () => Navigator.pop(context, _selected),
          child: Text(l10n.startAction),
        ),
      ],
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
