import 'package:flutter/material.dart';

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
        Text('Stock counts', style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Count a warehouse or any location. Confirming a count records '
          'adjustment movements for the differences.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (canManageCounts) ...[
          FilledButton.icon(
            key: const Key('start-stock-count'),
            onPressed: () => _startCount(context, activeLocations.toList()),
            icon: const Icon(Icons.playlist_add_check),
            label: const Text('Start stock count'),
          ),
          const SizedBox(height: 20),
        ],
        Text('Count history', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        if (sessions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No stock counts yet. Start a count to begin.'),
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
                      ? 'Entire warehouse'
                      : locationNames[session.locationId] ??
                            'Archived location',
                ),
                subtitle: Text(
                  '${session.createdAt.toLocal()} · '
                  '${session.completedLineCount}/${session.lines.length} counted'
                  '${session.isCompleted ? ' · Completed' : ' · In progress'}',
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
      _showMessage(context, 'Create an active bin location before counting.');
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
    final sortedLocations = widget.locations.toList()
      ..sort(
        (left, right) => locationPath(
          left,
          widget.locations,
        ).compareTo(locationPath(right, widget.locations)),
      );
    return AlertDialog(
      title: const Text('Start stock count'),
      content: DropdownButtonFormField<String>(
        key: const Key('stock-count-scope'),
        isExpanded: true,
        initialValue: _selected,
        decoration: const InputDecoration(labelText: 'Count scope'),
        items: [
          const DropdownMenuItem(
            value: '__all_locations__',
            child: Text('Entire warehouse'),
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
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('confirm-start-stock-count'),
          onPressed: () => Navigator.pop(context, _selected),
          child: const Text('Start'),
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
