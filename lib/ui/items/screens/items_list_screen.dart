import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../data/models/category.dart';
import '../../../data/models/item.dart';
import '../../../data/models/item_image.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/models/tag.dart';
import '../../../data/repositories/item_image_repository.dart';
import '../../../data/services/search_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/item_thumbnail.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';
import '../../home/screens/widgets/item_card.dart';

enum ItemQuickFilter { frequent, expiringSoon, expired, outOfStock, noPhoto }

ItemQuickFilter? parseItemQuickFilter(String? value) => switch (value) {
  'frequent' => ItemQuickFilter.frequent,
  'expiringSoon' => ItemQuickFilter.expiringSoon,
  'expired' => ItemQuickFilter.expired,
  'outOfStock' => ItemQuickFilter.outOfStock,
  'noPhoto' => ItemQuickFilter.noPhoto,
  _ => null,
};

class ItemsListScreen extends StatefulWidget {
  const ItemsListScreen({
    super.key,
    this.initialQuickFilter,
    this.autoFocusSearch = false,
  });

  final ItemQuickFilter? initialQuickFilter;
  final bool autoFocusSearch;

  @override
  State<ItemsListScreen> createState() => _ItemsListScreenState();
}

class _ItemsListScreenState extends State<ItemsListScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _selectedIds = <String>{};
  String _searchQuery = '';
  bool _selectionMode = false;
  bool _gridView = false;
  String? _locationFilterId;
  String? _categoryFilterId;
  String? _tagFilterId;
  ItemQuickFilter? _quickFilter;
  _ItemSort _sort = _ItemSort.updated;

  @override
  void initState() {
    super.initState();
    _quickFilter = widget.initialQuickFilter;
    if (widget.autoFocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(covariant ItemsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuickFilter != oldWidget.initialQuickFilter &&
        widget.initialQuickFilter != null) {
      _quickFilter = widget.initialQuickFilter;
    }
    if (widget.autoFocusSearch && !oldWidget.autoFocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<ItemBloc, ItemState>(
      listenWhen: (_, state) =>
          state is ItemOperationCompleted || state is ItemError,
      listener: (context, state) {
        if (state is ItemOperationCompleted) {
          setState(() {
            _selectionMode = false;
            _selectedIds.clear();
          });
          final message = switch (state.operation) {
            ItemOperation.deleted => l10n.deletedItems(state.count),
            ItemOperation.moved => l10n.movedItems(state.count),
            ItemOperation.categorized => l10n.categorizedItems(state.count),
          };
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        } else if (state is ItemError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          final activeIdentity = settingsState is SettingsLoaded
              ? settingsState.settings.activeIdentity
              : null;
          final gridView = settingsState is SettingsLoaded
              ? settingsState.settings.itemGridViewFor(activeIdentity)
              : _gridView;
          return Scaffold(
            body: CenteredContentContainer(
              maxWidth: 1160,
              child: Column(
                children: [
                  _buildSearch(context, l10n, gridView),
                if (_searchQuery.trim().isEmpty)
                  _buildQuickFilters(context, l10n),
                if (_selectionMode) _buildSelectionBar(context, l10n),
                Expanded(
                  child: BlocBuilder<ItemBloc, ItemState>(
                    builder: (context, state) {
                      if (state is ItemLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state is ItemError) {
                        return EmptyState(
                          icon: Icons.error_outline,
                          message: state.message,
                          actionLabel: l10n.retry,
                          onAction: () =>
                              context.read<ItemBloc>().add(LoadItems()),
                        );
                      }
                      if (state is! ItemsLoaded) return const SizedBox.shrink();
                      if (_searchQuery.trim().isNotEmpty) {
                        return _GlobalSearchResults(
                          results: context.read<SearchService>().search(
                            _searchQuery,
                            identity: activeIdentity,
                            tagId: _tagFilterId,
                          ),
                        );
                      }
                      var items = state.isFiltered
                          ? state.filteredItems
                          : state.items;
                      if (activeIdentity != null) {
                        items = items
                            .where((item) => item.identity == activeIdentity)
                            .toList();
                      }
                      _selectedIds.removeWhere(
                        (id) => !state.items.any((item) => item.id == id),
                      );
                      if (items.isEmpty) {
                        return EmptyState(
                          icon: _searchQuery.isNotEmpty
                              ? Icons.search_off
                              : Icons.inventory_2_outlined,
                          message: _searchQuery.isNotEmpty
                              ? l10n.noResults
                              : l10n.noItems,
                          actionLabel: _searchQuery.isEmpty
                              ? l10n.addItem
                              : null,
                          onAction: _searchQuery.isEmpty
                              ? () => context.push('/items/add')
                              : null,
                        );
                      }
                      return BlocBuilder<SpaceBloc, SpaceState>(
                        builder: (context, spaceState) {
                          final spaces = spaceState is SpacesLoaded
                              ? spaceState.spaces
                              : <Space>[];
                          return BlocBuilder<LocationBloc, LocationState>(
                            builder: (context, locationState) {
                              final locations = locationState is LocationsLoaded
                                  ? locationState.locations
                                  : <Location>[];
                              return BlocBuilder<CategoryBloc, CategoryState>(
                                builder: (context, categoryState) {
                                  final categories =
                                      categoryState is CategoriesLoaded
                                      ? categoryState.categories
                                      : <Category>[];
                                  final imagesByItem = context
                                      .read<ItemImageRepository>()
                                      .groupByItemId();
                                  final filteredItems = _filterAndSort(
                                    items,
                                    locations,
                                    categories,
                                    imagesByItem,
                                  );
                                  _selectedIds.removeWhere(
                                    (id) => !filteredItems.any(
                                      (item) => item.id == id,
                                    ),
                                  );
                                  if (filteredItems.isEmpty &&
                                      _hasActiveFilters) {
                                    return EmptyState(
                                      icon: Icons.filter_list_off,
                                      message: l10n.noMatchingItems,
                                      actionLabel: l10n.clearFilters,
                                      onAction: () => setState(() {
                                        _locationFilterId = null;
                                        _categoryFilterId = null;
                                        _tagFilterId = null;
                                        _quickFilter = null;
                                      }),
                                    );
                                  }
                                  return _buildItems(
                                    context,
                                    l10n,
                                    filteredItems,
                                    spaces,
                                    locations,
                                    categories,
                                    imagesByItem,
                                    gridView,
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            ),
            floatingActionButton: _selectionMode
                ? null
                : FloatingActionButton.extended(
                    heroTag: 'add_item',
                    key: const ValueKey('add_item_fab'),
                    onPressed: () => context.push('/items/add'),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addItem),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSearch(
    BuildContext context,
    AppLocalizations l10n,
    bool gridView,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: TextField(
      key: const ValueKey('item_search_field'),
      controller: _searchController,
      focusNode: _searchFocusNode,
      decoration: InputDecoration(
        hintText: l10n.searchItemsHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_searchQuery.isNotEmpty)
              IconButton(
                tooltip: l10n.clearSearch,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              ),
            IconButton(
              tooltip: gridView ? l10n.listView : l10n.gridView,
              icon: Icon(
                gridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
              ),
              onPressed: () {
                setState(() => _gridView = !gridView);
                context.read<SettingsBloc>().add(UpdateItemGridView(!gridView));
              },
            ),
            IconButton(
              key: const ValueKey('item_filter_button'),
              tooltip: l10n.filterAndSort,
              icon: Badge(
                isLabelVisible:
                    _locationFilterId != null ||
                    _categoryFilterId != null ||
                    _tagFilterId != null,
                child: const Icon(Icons.tune),
              ),
              onPressed: _showFilters,
            ),
          ],
        ),
      ),
      onChanged: (value) {
        setState(() => _searchQuery = value);
      },
    ),
  );

  bool get _hasActiveFilters =>
      _locationFilterId != null ||
      _categoryFilterId != null ||
      _tagFilterId != null ||
      _quickFilter != null;

  Widget _buildQuickFilters(BuildContext context, AppLocalizations l10n) {
    final options = <(ItemQuickFilter, String, IconData)>[
      (
        ItemQuickFilter.frequent,
        l10n.quickFilterFrequent,
        Icons.star_outline_rounded,
      ),
      (
        ItemQuickFilter.expiringSoon,
        l10n.quickFilterExpiringSoon,
        Icons.schedule,
      ),
      (ItemQuickFilter.expired, l10n.quickFilterExpired, Icons.error_outline),
      (
        ItemQuickFilter.outOfStock,
        l10n.quickFilterOutOfStock,
        Icons.remove_shopping_cart_outlined,
      ),
      (
        ItemQuickFilter.noPhoto,
        l10n.quickFilterNoPhoto,
        Icons.hide_image_outlined,
      ),
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final (filter, label, icon) = options[index];
          final selected = _quickFilter == filter;
          return FilterChip(
            key: ValueKey('quick_filter_${filter.name}'),
            avatar: Icon(icon, size: 16),
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            onSelected: (enabled) => setState(() {
              _quickFilter = enabled ? filter : null;
              _selectionMode = false;
              _selectedIds.clear();
            }),
          );
        },
      ),
    );
  }

  Widget _buildSelectionBar(BuildContext context, AppLocalizations l10n) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.cancelSelection,
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _selectionMode = false;
                _selectedIds.clear();
              }),
            ),
            Expanded(child: Text(l10n.selectedCount(_selectedIds.length))),
            IconButton(
              tooltip: l10n.move,
              icon: const Icon(Icons.drive_file_move_outline),
              onPressed: _selectedIds.isEmpty ? null : _moveSelected,
            ),
            IconButton(
              tooltip: l10n.moveToCategory,
              icon: const Icon(Icons.category_outlined),
              onPressed: _selectedIds.isEmpty ? null : _categorizeSelected,
            ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _selectedIds.isEmpty ? null : _deleteSelected,
            ),
          ],
        ),
      );

  Widget _buildItems(
    BuildContext context,
    AppLocalizations l10n,
    List<Item> items,
    List<Space> spaces,
    List<Location> locations,
    List<Category> categories,
    Map<String, List<ItemImage>> imagesByItem,
    bool gridView,
  ) {
    final spacesById = {for (final space in spaces) space.id: space};
    final locationsById = {for (final loc in locations) loc.id: loc};
    final categoriesById = {for (final cat in categories) cat.id: cat};
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              Text(
                l10n.itemsCount(items.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              if (_selectionMode)
                TextButton(
                  onPressed: () => setState(() {
                    if (_selectedIds.length == items.length) {
                      _selectedIds.clear();
                    } else {
                      _selectedIds.addAll(items.map((item) => item.id));
                    }
                  }),
                  child: Text(l10n.selectAll),
                ),
            ],
          ),
        ),
        Expanded(
          child: gridView
              ? GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .72,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, index) {
                    final item = items[index];
                    final itemImages = imagesByItem[item.id];
                    return _ItemGridTile(
                      item: item,
                      imagePath: itemImages?.firstOrNull?.filePath,
                      locationPath: _fullLocationPath(
                        item.locationId,
                        locationsById,
                        spacesById,
                      ),
                      categoryLabel: categoriesById[item.categoryId]?.name,
                      selected: _selectedIds.contains(item.id),
                      selectionMode: _selectionMode,
                      onTap: () => _tapItem(item.id),
                      onLongPress: () => _selectItem(item.id),
                    );
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return ItemCard(
                      itemId: item.id,
                      name: item.name,
                      quantity: item.quantity,
                      isFrequent: item.isFrequent,
                      expiryDate: item.expiryDate,
                      locationPath: _fullLocationPath(
                        item.locationId,
                        locationsById,
                        spacesById,
                      ),
                      categoryLabel: categoriesById[item.categoryId]?.name,
                      images: imagesByItem[item.id] ?? const [],
                      selected: _selectedIds.contains(item.id),
                      selectionMode: _selectionMode,
                      onSelectionChanged: (_) => _selectItem(item.id),
                      onLongPress: () => _selectItem(item.id),
                      onTap: () => _tapItem(item.id),
                    );
                  },
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                ),
        ),
      ],
    );
  }

  List<Item> _filterAndSort(
    List<Item> items,
    List<Location> locations,
    List<Category> categories,
    Map<String, List<ItemImage>> imagesByItem,
  ) {
    final categoryIds = _categoryFilterId == null
        ? null
        : _descendants(
            _categoryFilterId!,
            categories,
            (value) => value.id,
            (value) => value.parentId,
          );
    final result = items.where((item) {
      if (_locationFilterId != null && item.locationId != _locationFilterId) {
        return false;
      }
      if (categoryIds != null && !categoryIds.contains(item.categoryId)) {
        return false;
      }
      if (_tagFilterId != null && !item.tags.contains(_tagFilterId)) {
        return false;
      }
      return switch (_quickFilter) {
        null => true,
        ItemQuickFilter.frequent => item.isFrequent,
        ItemQuickFilter.expiringSoon =>
          item.expiryDate != null && item.expiryDate!.isExpiringSoon,
        ItemQuickFilter.expired =>
          item.expiryDate != null && item.expiryDate!.isExpired,
        ItemQuickFilter.outOfStock => item.quantity <= 0,
        ItemQuickFilter.noPhoto => imagesByItem[item.id]?.isNotEmpty != true,
      };
    }).toList();
    switch (_sort) {
      case _ItemSort.name:
        result.sort((a, b) => a.name.compareTo(b.name));
      case _ItemSort.quantity:
        result.sort((a, b) => b.quantity.compareTo(a.quantity));
      case _ItemSort.expiry:
        result.sort(
          (a, b) => (a.expiryDate ?? DateTime(9999)).compareTo(
            b.expiryDate ?? DateTime(9999),
          ),
        );
      case _ItemSort.updated:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return result;
  }

  Future<void> _showFilters() async {
    final locations = context.read<LocationBloc>().state;
    final categories = context.read<CategoryBloc>().state;
    final tags = context.read<TagBloc>().state;
    if (locations is! LocationsLoaded ||
        categories is! CategoriesLoaded ||
        tags is! TagsLoaded) {
      return;
    }
    final selection = await showAdaptiveSheet<_ItemFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      showDesktopCloseButton: false,
      builder: (context) => _ItemFiltersSheet(
        initialLocationId: _locationFilterId,
        initialCategoryId: _categoryFilterId,
        initialTagId: _tagFilterId,
        initialSort: _sort,
        locations: _sortedLocations(locations.locations),
        categories: _sortedCategories(categories.categories),
        tags: _sortedTags(tags.tags),
      ),
    );
    if (selection != null && mounted) {
      setState(() {
        _locationFilterId = selection.locationId;
        _categoryFilterId = selection.categoryId;
        _tagFilterId = selection.tagId;
        _sort = selection.sort;
        _selectionMode = false;
        _selectedIds.clear();
      });
    }
  }

  void _tapItem(String id) {
    if (_selectionMode) {
      _selectItem(id);
    } else {
      context.push('/items/$id');
    }
  }

  void _selectItem(String id) => setState(() {
    _selectionMode = true;
    _selectedIds.contains(id) ? _selectedIds.remove(id) : _selectedIds.add(id);
  });

  Future<void> _moveSelected() async {
    final locations = context.read<LocationBloc>().state;
    if (locations is! LocationsLoaded) return;
    final spaceState = context.read<SpaceBloc>().state;
    final spaces = spaceState is SpacesLoaded ? spaceState.spaces : <Space>[];
    final destination = await showAdaptiveSheet<String>(
      context: context,
      title: AppLocalizations.of(context).moveToLocation,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: _sortedLocations(locations.locations)
            .map(
              (location) => ListTile(
                leading: const Icon(Icons.place_outlined),
                title: Text(
                  _moveDestinationPath(location, locations.locations, spaces),
                ),
                onTap: () => Navigator.pop(context, location.id),
              ),
            )
            .toList(),
      ),
    );
    if (destination != null && mounted) {
      context.read<ItemBloc>().add(
        MoveItems(_selectedIds.toList(), destination),
      );
    }
  }

  Future<void> _categorizeSelected() async {
    final state = context.read<CategoryBloc>().state;
    if (state is! CategoriesLoaded) return;
    final result = await showAdaptiveSheet<_CategoryDestinationResult>(
      context: context,
      title: AppLocalizations.of(context).moveToCategory,
      showDragHandle: true,
      builder: (context) => _CategoryDestinationSheet(
        categories: state.categories,
        title: AppLocalizations.of(context).moveToCategory,
        uncategorizedLabel: AppLocalizations.of(context).uncategorized,
      ),
    );
    if (result == null || !mounted) return;
    context.read<ItemBloc>().add(
      CategorizeItems(_selectedIds.toList(), result.categoryId),
    );
  }

  Future<void> _deleteSelected() async {
    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteItemsTitle(count)),
        content: Text(AppLocalizations.of(context).deleteItemsMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<ItemBloc>().add(DeleteItems(_selectedIds.toList()));
    }
  }

  String? _fullLocationPath(
    String id,
    Map<String, Location> locationsById,
    Map<String, Space> spacesById,
  ) {
    final loc = locationsById[id];
    if (loc == null) return null;
    final space = spacesById[loc.spaceId];
    return space == null ? loc.name : '${space.name} > ${loc.name}';
  }

  String _moveDestinationPath(
    Location location,
    List<Location> locations,
    List<Space> spaces,
  ) {
    final space = spaces
        .where((value) => value.id == location.spaceId)
        .firstOrNull;
    return space == null ? location.name : '${space.name} > ${location.name}';
  }
}

List<Location> _sortedLocations(List<Location> locations) =>
    List.of(locations)..sort(
      (left, right) => compareNames(
        leftName: _locationPathFor(left.id, locations),
        leftId: left.id,
        rightName: _locationPathFor(right.id, locations),
        rightId: right.id,
      ),
    );

List<Category> _sortedCategories(List<Category> categories) =>
    List.of(categories)..sort(
      (left, right) => compareNames(
        leftName: _categoryPathFor(left.id, categories),
        leftId: left.id,
        rightName: _categoryPathFor(right.id, categories),
        rightId: right.id,
      ),
    );

List<Tag> _sortedTags(List<Tag> tags) => List.of(tags)
  ..sort(
    (left, right) => compareNames(
      leftName: left.name,
      leftId: left.id,
      rightName: right.name,
      rightId: right.id,
    ),
  );

class _ItemGridTile extends StatelessWidget {
  const _ItemGridTile({
    required this.item,
    required this.imagePath,
    required this.locationPath,
    required this.categoryLabel,
    required this.selected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  final Item item;
  final String? imagePath;
  final String? locationPath;
  final String? categoryLabel;
  final bool selected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  children: [
                    Center(
                      child: Opacity(
                        opacity: item.quantity <= 0 ? 0.6 : 1,
                        child: ItemThumbnail(
                          imagePath: imagePath,
                          size: constraints.maxWidth,
                          label: item.name,
                          colorSeed: categoryLabel ?? item.name,
                        ),
                      ),
                    ),
                    if (selectionMode)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Checkbox(
                          value: selected,
                          onChanged: (_) => onTap(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  item.quantity <= 0
                      ? AppLocalizations.of(context).outOfStock
                      : '×${item.quantity}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: item.quantity <= 0
                        ? Theme.of(context).colorScheme.error
                        : null,
                    fontWeight: item.quantity <= 0 ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ),
            if (categoryLabel != null)
              Text(
                categoryLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            if (locationPath != null)
              Text(
                locationPath!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    ),
  );
}

class _GlobalSearchResults extends StatelessWidget {
  const _GlobalSearchResults({required this.results});

  final List<SearchResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        message: AppLocalizations.of(context).noResults,
      );
    }
    final groups = <SearchResultType, List<SearchResult>>{
      for (final type in SearchResultType.values) type: [],
    };
    for (final result in results) {
      groups[result.type]!.add(result);
    }
    final entries = <Object>[];
    for (final type in SearchResultType.values) {
      final group = groups[type]!;
      if (group.isNotEmpty) {
        entries.add(type);
        entries.addAll(group);
      }
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: entries.length,
      itemBuilder: (_, index) {
        final entry = entries[index];
        if (entry is SearchResultType) {
          return Padding(
            padding: EdgeInsets.fromLTRB(4, index == 0 ? 0 : 20, 4, 6),
            child: Text(
              _groupTitle(context, entry),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          );
        }
        final result = entry as SearchResult;
        final (icon, route) = switch (result.type) {
          SearchResultType.item => (
            Icons.inventory_2_outlined,
            '/items/${result.id}',
          ),
          SearchResultType.location => (
            Icons.place_outlined,
            '/spaces/${result.spaceId}/${result.locationId}/edit',
          ),
          SearchResultType.space => (
            Icons.home_work_outlined,
            '/spaces/${result.spaceId}',
          ),
          SearchResultType.suite => (
            Icons.widgets_outlined,
            '/suites/${result.id}',
          ),
        };
        final details = [
          if (result.subtitle?.isNotEmpty == true) result.subtitle!,
          if (result.type == SearchResultType.space) l10n.spaceResults,
          if (result.type == SearchResultType.suite && result.itemCount != null)
            l10n.itemsCount(result.itemCount!),
          if (result.locationPath.isNotEmpty) result.locationPath,
        ];
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            leading: Icon(icon),
            title: Text(result.title),
            subtitle: details.isEmpty
                ? null
                : Text(
                    details.join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(route),
          ),
        );
      },
    );
  }

  String _groupTitle(BuildContext context, SearchResultType type) {
    final l10n = AppLocalizations.of(context);
    return switch (type) {
      SearchResultType.item => l10n.itemResults,
      SearchResultType.location => l10n.locationResults,
      SearchResultType.space => l10n.spaceResults,
      SearchResultType.suite => l10n.suiteResults,
    };
  }
}

enum _ItemSort { updated, name, quantity, expiry }

class _ItemFilters {
  const _ItemFilters({
    required this.locationId,
    required this.categoryId,
    required this.tagId,
    required this.sort,
  });

  final String? locationId;
  final String? categoryId;
  final String? tagId;
  final _ItemSort sort;
}

class _ItemFiltersSheet extends StatefulWidget {
  const _ItemFiltersSheet({
    required this.initialLocationId,
    required this.initialCategoryId,
    required this.initialTagId,
    required this.initialSort,
    required this.locations,
    required this.categories,
    required this.tags,
  });

  final String? initialLocationId;
  final String? initialCategoryId;
  final String? initialTagId;
  final _ItemSort initialSort;
  final List<Location> locations;
  final List<Category> categories;
  final List<Tag> tags;

  @override
  State<_ItemFiltersSheet> createState() => _ItemFiltersSheetState();
}

class _ItemFiltersSheetState extends State<_ItemFiltersSheet> {
  late String? _locationId = widget.initialLocationId;
  late String? _categoryId = widget.initialCategoryId;
  late String? _tagId = widget.initialTagId;
  late _ItemSort _sort = widget.initialSort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget buildContent(BuildContext context, ScrollController? scrollController) {
      final list = ListView(
        controller: scrollController,
        shrinkWrap: scrollController == null,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        children: [
          _FilterSelectionTile(
            key: const ValueKey('item_filter_location_tile'),
            icon: Icons.place_outlined,
            label: l10n.locations,
            value: _locationId == null
                ? l10n.allLocations
                : _locationPathFor(_locationId!, widget.locations),
            onTap: _pickLocation,
          ),
          const SizedBox(height: 8),
          _FilterSelectionTile(
            key: const ValueKey('item_filter_category_tile'),
            icon: Icons.category_outlined,
            label: l10n.categories,
            value: _categoryId == null
                ? l10n.allCategories
                : _categoryPathFor(_categoryId!, widget.categories),
            onTap: _pickCategory,
          ),
          const SizedBox(height: 8),
          _FilterSelectionTile(
            key: const ValueKey('item_filter_tag_tile'),
            icon: Icons.sell_outlined,
            label: l10n.filterByTag,
            value: _tagId == null
                ? l10n.allTags
                : widget.tags
                          .where((tag) => tag.id == _tagId)
                          .firstOrNull
                          ?.name ??
                      l10n.allTags,
            onTap: _pickTag,
          ),
          const SizedBox(height: 20),
          Text(
            l10n.sortBy,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          ..._ItemSort.values.map(
            (sort) => RadioListTile<_ItemSort>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: sort,
              groupValue: _sort,
              title: Text(_sortLabel(l10n, sort)),
              onChanged: (value) => setState(() => _sort = value!),
            ),
          ),
        ],
      );

      return Material(
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          mainAxisSize: scrollController == null
              ? MainAxisSize.min
              : MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filterAndSort,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            if (scrollController == null)
              Flexible(child: list)
            else
              Expanded(child: list),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _locationId = null;
                        _categoryId = null;
                        _tagId = null;
                        _sort = _ItemSort.updated;
                      }),
                      child: Text(l10n.clear),
                    ),
                    const Spacer(),
                    FilledButton(
                      key: const ValueKey('item_filter_apply_button'),
                      onPressed: () => Navigator.pop(
                        context,
                        _ItemFilters(
                          locationId: _locationId,
                          categoryId: _categoryId,
                          tagId: _tagId,
                          sort: _sort,
                        ),
                      ),
                      child: Text(l10n.apply),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (context.isWideLayout) {
      return buildContent(context, null);
    }
    return DraggableScrollableSheet(
      initialChildSize: .72,
      minChildSize: .48,
      maxChildSize: .92,
      expand: false,
      builder: buildContent,
    );
  }

  Future<void> _pickLocation() async {
    final selected = await _showChoices<String>(
      title: AppLocalizations.of(context).locations,
      selected: _locationId,
      choices: [
        _FilterChoice(
          value: null,
          label: AppLocalizations.of(context).allLocations,
        ),
        ...widget.locations.map(
          (location) => _FilterChoice(
            value: location.id,
            label: _locationPathFor(location.id, widget.locations),
          ),
        ),
      ],
    );
    if (selected != null && mounted) {
      setState(() => _locationId = selected.value);
    }
  }

  Future<void> _pickCategory() async {
    final selected = await _showChoices<String>(
      title: AppLocalizations.of(context).categories,
      selected: _categoryId,
      choices: [
        _FilterChoice(
          value: null,
          label: AppLocalizations.of(context).allCategories,
        ),
        ...widget.categories.map(
          (category) => _FilterChoice(
            value: category.id,
            label: _categoryPathFor(category.id, widget.categories),
          ),
        ),
      ],
    );
    if (selected != null && mounted) {
      setState(() => _categoryId = selected.value);
    }
  }

  Future<void> _pickTag() async {
    final selected = await _showChoices<String>(
      title: AppLocalizations.of(context).filterByTag,
      selected: _tagId,
      choices: [
        _FilterChoice(value: null, label: AppLocalizations.of(context).allTags),
        ...widget.tags.map(
          (tag) => _FilterChoice(value: tag.id, label: tag.name),
        ),
      ],
    );
    if (selected != null && mounted) setState(() => _tagId = selected.value);
  }

  Future<_FilterSelection<T>?> _showChoices<T>({
    required String title,
    required T? selected,
    required List<_FilterChoice<T>> choices,
  }) => showAdaptiveSheet<_FilterSelection<T>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    showDesktopCloseButton: false,
    builder: (context) =>
        _FilterChoicesSheet(title: title, selected: selected, choices: choices),
  );

  String _sortLabel(AppLocalizations l10n, _ItemSort sort) => switch (sort) {
    _ItemSort.updated => l10n.recentlyUpdated,
    _ItemSort.name => l10n.sortByName,
    _ItemSort.quantity => l10n.sortByQuantity,
    _ItemSort.expiry => l10n.expiryDate,
  };
}

class _FilterSelectionTile extends StatelessWidget {
  const _FilterSelectionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _FilterChoice<T> {
  const _FilterChoice({required this.value, required this.label});

  final T? value;
  final String label;
}

class _FilterSelection<T> {
  const _FilterSelection(this.value);

  final T? value;
}

class _FilterChoicesSheet<T> extends StatelessWidget {
  const _FilterChoicesSheet({
    required this.title,
    required this.selected,
    required this.choices,
  });

  final String title;
  final T? selected;
  final List<_FilterChoice<T>> choices;

  @override
  Widget build(BuildContext context) {
    Widget buildContent(BuildContext context, ScrollController? scrollController) {
      final list = ListView.builder(
        controller: scrollController,
        shrinkWrap: scrollController == null,
        itemCount: choices.length,
        itemBuilder: (context, index) {
          final choice = choices[index];
          return ListTile(
            title: Text(choice.label),
            trailing: choice.value == selected
                ? Icon(
                    Icons.check,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            onTap: () =>
                Navigator.pop(context, _FilterSelection<T>(choice.value)),
          );
        },
      );

      return Material(
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          mainAxisSize: scrollController == null
              ? MainAxisSize.min
              : MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            if (scrollController == null)
              Flexible(child: list)
            else
              Expanded(child: list),
          ],
        ),
      );
    }

    if (context.isWideLayout) {
      return buildContent(context, null);
    }
    return DraggableScrollableSheet(
      initialChildSize: .58,
      minChildSize: .36,
      maxChildSize: .9,
      expand: false,
      builder: buildContent,
    );
  }
}

Set<String> _descendants<T>(
  String rootId,
  List<T> values,
  String Function(T value) id,
  String? Function(T value) parentId,
) {
  final result = {rootId};
  var changed = true;
  while (changed) {
    changed = false;
    for (final value in values) {
      if (result.contains(parentId(value)) && result.add(id(value))) {
        changed = true;
      }
    }
  }
  return result;
}

String _locationPathFor(String id, List<Location> locations) {
  return locations.where((location) => location.id == id).firstOrNull?.name ??
      '';
}

class _CategoryDestinationResult {
  const _CategoryDestinationResult(this.categoryId);

  final String? categoryId;
}

class _CategoryDestinationSheet extends StatelessWidget {
  const _CategoryDestinationSheet({
    required this.categories,
    required this.title,
    required this.uncategorizedLabel,
  });

  final List<Category> categories;
  final String title;
  final String uncategorizedLabel;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        if (!context.isWideLayout)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
        ListTile(
          leading: const Icon(Icons.remove_circle_outline),
          title: Text(uncategorizedLabel),
          onTap: () =>
              Navigator.pop(context, const _CategoryDestinationResult(null)),
        ),
        ..._sortedCategories(categories).map(
          (category) => ListTile(
            leading: Icon(
              category.parentId == null
                  ? Icons.folder_outlined
                  : Icons.subdirectory_arrow_right,
            ),
            title: Text(_categoryPathFor(category.id, categories)),
            onTap: () =>
                Navigator.pop(context, _CategoryDestinationResult(category.id)),
          ),
        ),
      ],
    ),
  );
}

String _categoryPathFor(String id, List<Category> categories) {
  final byId = {for (final category in categories) category.id: category};
  final parts = <String>[];
  final visited = <String>{};
  String? current = id;
  while (current != null && visited.add(current)) {
    final category = byId[current];
    if (category == null) break;
    parts.insert(0, category.name);
    current = category.parentId;
  }
  return parts.join(' > ');
}
