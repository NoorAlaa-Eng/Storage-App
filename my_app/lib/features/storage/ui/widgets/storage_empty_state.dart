import 'package:flutter/material.dart';

class StorageEmptyState extends StatelessWidget {
  const StorageEmptyState({super.key, required this.hasItems, this.onAdd});

  final bool hasItems;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Icon(
              hasItems ? Icons.search_off : Icons.inventory_2_outlined,
              size: 36,
              color: colors.secondary,
            ),
            const SizedBox(height: 12),
            Text(
              hasItems ? 'No matching items' : 'Nothing in storage yet',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              hasItems
                  ? 'Try another name, category, or location.'
                  : 'Add your first item to start keeping track.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            if (!hasItems && onAdd != null) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add your first item'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
