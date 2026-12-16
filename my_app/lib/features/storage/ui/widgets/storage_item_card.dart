import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteItemTitle(item.name)),
        content: Text(l10n.deleteItemMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                      l10n.itemCardSubtitle(
                        localizedCategory(l10n, item.category),
                        item.location,
                      ),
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
                            l10n.itemLowStock,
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
                  tooltip: l10n.editItemTooltip(item.name),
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
      label: l10n.itemSemantics(
        item.name,
        item.currentStock,
        localizedUnit(l10n, item.unitOfMeasure),
        localizedCategory(l10n, item.category),
        item.location,
      ),
      hint: onDelete == null ? l10n.tapForDetails : l10n.tapForDetailsSwipe,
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
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsetsDirectional.only(end: 20),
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
