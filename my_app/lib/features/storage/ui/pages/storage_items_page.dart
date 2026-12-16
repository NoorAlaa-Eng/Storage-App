import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/models/app_user.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../models/storage_item.dart';
import '../../state/storage_controller.dart';
import '../widgets/storage_category_style.dart';
import '../widgets/storage_empty_state.dart';
import '../widgets/storage_item_card.dart';

class StorageItemsPage extends StatefulWidget {
  const StorageItemsPage({
    super.key,
    required this.items,
    required this.hasStoredItems,
    required this.initialQuery,
    required this.categoryFilter,
    required this.sortOption,
    required this.onQueryChanged,
    required this.onCategoryFilterChanged,
    required this.onSortChanged,
    required this.onRefresh,
    required this.role,
    required this.onLogout,
    required this.onOpenActivity,
    required this.onOpenItem,
    this.onAdd,
    this.onEdit,
    this.onDelete,
    this.onManageUsers,
    this.onOpenSettings,
  });

  final List<StorageItem> items;
  final bool hasStoredItems;
  final String initialQuery;
  final String categoryFilter;
  final StorageSortOption sortOption;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onCategoryFilterChanged;
  final ValueChanged<StorageSortOption> onSortChanged;
  final Future<void> Function() onRefresh;
  final UserRole role;
  final VoidCallback onLogout;
  final VoidCallback onOpenActivity;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onAdd;
  final VoidCallback? onManageUsers;
  final ValueChanged<StorageItem> onOpenItem;
  final ValueChanged<StorageItem>? onEdit;
  final ValueChanged<StorageItem>? onDelete;

  @override
  State<StorageItemsPage> createState() => _StorageItemsPageState();
}

class _StorageItemsPageState extends State<StorageItemsPage> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void didUpdateWidget(covariant StorageItemsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery &&
        widget.initialQuery != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.initialQuery,
        selection: TextSelection.collapsed(offset: widget.initialQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      widget.onQueryChanged(query);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    widget.onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final categories = ['All', ...AppConstants.storageCategories];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useGrid =
            constraints.maxWidth >= 900 &&
            MediaQuery.textScalerOf(context).scale(1) < 1.3;

        return RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    BrandHeader(
                      role: widget.role,
                      onAdd: widget.onAdd,
                      onLogout: widget.onLogout,
                      onOpenActivity: widget.onOpenActivity,
                      onOpenSettings: widget.onOpenSettings,
                      onManageUsers: widget.onManageUsers,
                    ),
                    const SizedBox(height: 28),
                    Text(l10n.storageTitle, style: textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(l10n.storageSubtitle, style: textTheme.bodyLarge),
                    const SizedBox(height: 22),
                    TextField(
                      key: const Key('storage-search'),
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        labelText: l10n.searchItems,
                        hintText: l10n.searchItemsHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                key: const Key('clear-storage-search'),
                                tooltip: l10n.clearSearch,
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close),
                              ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final category in categories)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: _CategoryFilterChip(
                                category: category,
                                selected: widget.categoryFilter == category,
                                onSelected: () {
                                  unawaited(HapticFeedback.selectionClick());
                                  widget.onCategoryFilterChanged(category);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.allItems,
                            style: textTheme.titleLarge,
                          ),
                        ),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            widget.items.length == 1
                                ? l10n.itemCountOne(widget.items.length)
                                : l10n.itemCount(widget.items.length),
                            style: textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(width: 8),
                        PopupMenuButton<StorageSortOption>(
                          tooltip: l10n.sortItems,
                          initialValue: widget.sortOption,
                          onSelected: widget.onSortChanged,
                          itemBuilder: (context) => StorageSortOption.values
                              .map(
                                (option) => PopupMenuItem(
                                  value: option,
                                  child: Text(_sortLabel(l10n, option)),
                                ),
                              )
                              .toList(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.sort, color: colors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  _sortLabel(l10n, widget.sortOption),
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ]),
                ),
              ),
              if (widget.items.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
                  sliver: SliverToBoxAdapter(
                    child: StorageEmptyState(
                      hasItems: widget.hasStoredItems,
                      onAdd: widget.onAdd,
                    ),
                  ),
                )
              else if (useGrid)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
                  sliver: SliverGrid(
                    key: const Key('storage-grid'),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 460,
                          mainAxisExtent: 240,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 0,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = widget.items[index];
                      return _buildAnimatedItem(item);
                    }, childCount: widget.items.length),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
                  sliver: SliverList(
                    key: const Key('storage-list'),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = widget.items[index];
                      return _buildAnimatedItem(item);
                    }, childCount: widget.items.length),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedItem(StorageItem item) {
    return _EnteringStorageItem(
      key: ValueKey(item.id),
      child: StorageItemCard(
        item: item,
        onTap: () => widget.onOpenItem(item),
        onEdit: widget.onEdit,
        onDelete: widget.onDelete,
      ),
    );
  }

  String _sortLabel(AppLocalizations l10n, StorageSortOption option) =>
      switch (option) {
        StorageSortOption.newest => l10n.sortNewest,
        StorageSortOption.name => l10n.sortName,
        StorageSortOption.quantity => l10n.sortQuantity,
      };
}

class _EnteringStorageItem extends StatelessWidget {
  const _EnteringStorageItem({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - progress)),
          child: child,
        ),
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  final String category;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final style = StorageCategoryStyle.forCategory(category, colors);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: style.accentColor.withValues(alpha: 0.12),
                  blurRadius: 6,
                ),
              ]
            : const [],
      ),
      child: FilterChip(
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onSelected(),
        avatar: Icon(style.icon, size: 18, color: style.accentColor),
        label: Text(localizedCategory(l10n, category)),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: selected ? style.accentColor : colors.onSurface,
        ),
        selectedColor: style.softColor,
        side: BorderSide(
          color: selected ? style.accentColor : colors.outlineVariant,
        ),
      ),
    );
  }
}
