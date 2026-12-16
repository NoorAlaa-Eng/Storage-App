import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../models/storage_location.dart';

Future<StorageLocation?> showLocationPicker(
  BuildContext context, {
  required Iterable<StorageLocation> locations,
  String? selectedLocationId,
}) {
  return showModalBottomSheet<StorageLocation>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => LocationPickerSheet(
      locations: locations.toList(),
      selectedLocationId: selectedLocationId,
    ),
  );
}

class LocationPickerSheet extends StatefulWidget {
  const LocationPickerSheet({
    super.key,
    required this.locations,
    this.selectedLocationId,
  });

  final List<StorageLocation> locations;
  final String? selectedLocationId;

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  late final List<StorageLocation> _bins;
  late final Map<String, String> _paths;
  final _searchController = TextEditingController();
  final Map<LocationLevel, String?> _selection = {};
  String? _selectedBinId;

  @override
  void initState() {
    super.initState();
    final activeLocations = widget.locations
        .where((location) => location.isActive)
        .toList();
    _paths = {
      for (final location in activeLocations)
        location.id: locationPath(location, activeLocations),
    };
    _bins = activeLocations
        .where((location) => location.level == LocationLevel.bin)
        .toList();
    _selectedBinId = widget.selectedLocationId;

    final selected = activeLocations
        .where((location) => location.id == widget.selectedLocationId)
        .firstOrNull;
    if (selected != null) {
      var current = selected;
      _selection[current.level] = current.id;
      while (current.parentId != null) {
        final parent = activeLocations
            .where((location) => location.id == current.parentId)
            .firstOrNull;
        if (parent == null) break;
        _selection[parent.level] = parent.id;
        current = parent;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StorageLocation> _childrenOf(LocationLevel level, String? parentId) {
    return widget.locations
        .where(
          (location) =>
              location.isActive &&
              location.level == level &&
              location.parentId == parentId,
        )
        .toList()
      ..sort(
        (left, right) =>
            left.name.toLowerCase().compareTo(right.name.toLowerCase()),
      );
  }

  void _selectLevel(LocationLevel level, String? id) {
    setState(() {
      final levelIndex = level.index;
      for (final childLevel in LocationLevel.values.skip(levelIndex + 1)) {
        _selection.remove(childLevel);
      }
      _selection[level] = id;
      _selectedBinId = level == LocationLevel.bin ? id : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final query = _searchController.text.trim().toLowerCase();
    final searchResults = query.isEmpty
        ? const <StorageLocation>[]
        : _bins
              .where(
                (bin) => (_paths[bin.id] ?? '').toLowerCase().contains(query),
              )
              .toList();
    final selectedBin = _selectedBinId == null
        ? null
        : _bins.where((bin) => bin.id == _selectedBinId).firstOrNull;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.84,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(
                l10n.locationPickerTitle,
                style: textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                key: const Key('location-picker-search'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.searchLocations,
                  hintText: l10n.searchLocationsHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clearLocationSearch,
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: query.isEmpty
                  ? _buildDrillDown(colors, textTheme)
                  : searchResults.isEmpty
                  ? Center(child: Text(l10n.noMatchingBins))
                  : ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [
                        for (final bin in searchResults)
                          Semantics(
                            selected: _selectedBinId == bin.id,
                            button: true,
                            child: ListTile(
                              leading: Icon(
                                _selectedBinId == bin.id
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                              ),
                              title: Text(bin.name),
                              subtitle: Text(_paths[bin.id] ?? bin.name),
                              onTap: () => _selectBin(bin.id),
                            ),
                          ),
                      ],
                    ),
            ),
            if (selectedBin != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('location-picker-confirm'),
                    onPressed: () => Navigator.pop(context, selectedBin),
                    child: Text(
                      l10n.useLocation(
                        _paths[selectedBin.id] ?? selectedBin.name,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrillDown(ColorScheme colors, TextTheme textTheme) {
    String? parentId;
    final controls = <Widget>[];
    for (final level in LocationLevel.values) {
      final options = _childrenOf(level, parentId);
      if (options.isEmpty) break;
      final selectedId = _selection[level];
      controls.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
          child: DropdownButtonFormField<String>(
            key: ValueKey('location-level-${level.name}'),
            isExpanded: true,
            initialValue: options.any((item) => item.id == selectedId)
                ? selectedId
                : null,
            decoration: InputDecoration(
              labelText: localizedLocationLevel(context.l10n, level),
              prefixIcon: Icon(_iconFor(level), color: colors.primary),
            ),
            items: options
                .map(
                  (location) => DropdownMenuItem(
                    value: location.id,
                    child: Text(location.name),
                  ),
                )
                .toList(),
            onChanged: (id) => _selectLevel(level, id),
          ),
        ),
      );
      if (selectedId == null) break;
      parentId = selectedId;
    }
    if (_bins.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.noLocationsHint,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ),
      );
    }
    return ListView(children: controls);
  }

  void _selectBin(String id) {
    final bin = _bins.firstWhere((location) => location.id == id);
    var current = bin;
    _selection[LocationLevel.bin] = bin.id;
    while (current.parentId != null) {
      final parent = widget.locations.firstWhere(
        (location) => location.id == current.parentId,
      );
      _selection[parent.level] = parent.id;
      current = parent;
    }
    setState(() => _selectedBinId = bin.id);
  }

  IconData _iconFor(LocationLevel level) => switch (level) {
    LocationLevel.warehouse => Icons.warehouse_outlined,
    LocationLevel.zone => Icons.grid_view_outlined,
    LocationLevel.aisle => Icons.view_week_outlined,
    LocationLevel.shelf => Icons.shelves,
    LocationLevel.bin => Icons.inventory_2_outlined,
  };
}
