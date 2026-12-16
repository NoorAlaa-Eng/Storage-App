import 'package:flutter/material.dart';

import '../../models/storage_item.dart';
import 'storage_category_style.dart';

class StorageItemCard extends StatelessWidget {
  const StorageItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final StorageItem item;
  final VoidCallback onTap;
  final ValueChanged<StorageItem>? onEdit;
  final ValueChanged<StorageItem>? onDelete;

  static String heroTag(StorageItem item) => 'storage-item-icon-${item.id}';

  Future<bool?> _confirmDelete(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        content: const Text('You can undo this from the next message.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final categoryStyle = StorageCategoryStyle.forCategory(
      item.category,
      colors,
    );
    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Hero(
                  tag: heroTag(item),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: categoryStyle.softColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      categoryStyle.icon,
                      color: categoryStyle.accentColor,
                      size: 21,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '×${item.currentStock}',
                          maxLines: 1,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${item.category}  ·  ${item.location}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    if (item.notes.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        item.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                    if (item.isLowStock) ...[
                      const SizedBox(height: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.errorContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          child: Text(
                            'Low stock',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onErrorContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Edit ${item.name}',
                  onPressed: () => onEdit!(item),
                  icon: const Icon(Icons.edit_outlined),
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label:
          'Item ${item.name}, current stock ${item.currentStock} '
          '${item.unitOfMeasure.label}, category '
          '${item.category}, location ${item.location}.',
      hint: onDelete == null
          ? 'Tap for details.'
          : 'Tap for details. Swipe left to delete.',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: onDelete == null
            ? card
            : Dismissible(
                key: ValueKey(item.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(context),
                onDismissed: (_) => onDelete!(item),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: colors.onErrorContainer,
                  ),
                ),
                child: card,
              ),
      ),
    );
  }
}
