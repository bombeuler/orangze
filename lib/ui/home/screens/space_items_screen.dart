import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_event.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../data/models/category.dart';
import '../../../data/models/item.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/repositories/item_image_repository.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/icon_picker.dart';
import '../../common/widgets/item_thumbnail.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';
import 'widgets/item_card.dart';

enum _SpaceBrowseMode { category, location }

class SpaceItemsScreen extends StatefulWidget {
  const SpaceItemsScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  State<SpaceItemsScreen> createState() => _SpaceItemsScreenState();
}

class _SpaceItemsScreenState extends State<SpaceItemsScreen> {
  final _selectedIds = <String>{};
  bool _selectionMode = false;
  _SpaceBrowseMode _browseMode = _SpaceBrowseMode.category;
  String? _focusedLocationId;
  String? _rootCategoryId;
  String? _childCategoryId;
  String? _locationId;
  bool _uncategorized = false;
  _SpaceItemSort _sort = _SpaceItemSort.updated;

  bool get _isLocationGridView =>
      _browseMode == _SpaceBrowseMode.location && _focusedLocationId == null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<ItemBloc, ItemState>(
          listenWhen: (_, state) =>
              state is ItemOperationCompleted || state is ItemError,
          listener: (context, state) {
            if (state is ItemOperationCompleted) {
              setState(_clearSelection);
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
        ),
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (_, state) =>
              state is LocationsLoaded || state is LocationError,
          listener: (context, state) {
            if (state is LocationsLoaded) {
              context.read<ItemBloc>().add(LoadItems());
            } else if (state is LocationError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          final activeIdentity = settingsState is SettingsLoaded
              ? settingsState.settings.activeIdentity
              : null;
          final gridView = settingsState is SettingsLoaded
              ? settingsState.settings.itemGridViewFor(activeIdentity)
              : false;
          return BlocBuilder<SpaceBloc, SpaceState>(
            builder: (context, spaceState) {
              final space = spaceState is SpacesLoaded
                  ? spaceState.spaces
                        .where((value) => value.id == widget.spaceId)
                        .firstOrNull
                  : null;
              if (space == null) {
                return Scaffold(
                  body: EmptyState(
                    icon: Icons.home_work_outlined,
                    message: l10n.noSpaces,
                  ),
                );
              }
              final useSplit = context.useSplitLayout;
              final hideItemTools = !useSplit && _isLocationGridView;
              return Scaffold(
                appBar: AppBar(
                  title: Text(space.name),
                  actions: [
                    if (_selectionMode) ...[
                      IconButton(
                        tooltip: l10n.move,
                        icon: const Icon(Icons.drive_file_move_outline),
                        onPressed: _selectedIds.isEmpty ? null : _moveSelected,
                      ),
                      IconButton(
                        tooltip: l10n.categorize,
                        icon: const Icon(Icons.category_outlined),
                        onPressed: _selectedIds.isEmpty
                            ? null
                            : _categorizeSelected,
                      ),
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: _selectedIds.isEmpty
                            ? null
                            : _deleteSelected,
                      ),
                      IconButton(
                        tooltip: l10n.cancelSelection,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_clearSelection),
                      ),
                    ] else ...[
                      if (!useSplit && _browseMode == _SpaceBrowseMode.category) ...[
                        BlocBuilder<CategoryBloc, CategoryState>(
                          builder: (context, state) {
                            final children =
                                state is CategoriesLoaded &&
                                    _rootCategoryId != null
                                ? state.categories
                                      .where(
                                        (category) =>
                                            category.parentId ==
                                            _rootCategoryId,
                                      )
                                      .toList()
                                : const <Category>[];
                            if (children.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return IconButton(
                              tooltip: l10n.allInCategory,
                              icon: Badge(
                                isLabelVisible: _childCategoryId != null,
                                child: const Icon(Icons.category_outlined),
                              ),
                              onPressed: () =>
                                  _showChildCategoryFilter(children),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: l10n.locationFilter,
                          icon: Badge(
                            isLabelVisible: _locationId != null,
                            child: const Icon(Icons.place_outlined),
                          ),
                          onPressed: () => _showLocationFilter(space),
                        ),
                      ],
                      if (!hideItemTools) ...[
                        IconButton(
                          tooltip: gridView ? l10n.listView : l10n.gridView,
                          icon: Icon(
                            gridView
                                ? Icons.view_list_rounded
                                : Icons.grid_view_rounded,
                          ),
                          onPressed: () => context.read<SettingsBloc>().add(
                            UpdateItemGridView(!gridView),
                          ),
                        ),
                        PopupMenuButton<_SpaceItemSort>(
                          key: const ValueKey('space_item_sort_button'),
                          tooltip: l10n.sortBy,
                          icon: const Icon(Icons.sort),
                          initialValue: _sort,
                          onSelected: (sort) => setState(() => _sort = sort),
                          itemBuilder: (context) => _SpaceItemSort.values
                              .map(
                                (sort) => PopupMenuItem(
                                  value: sort,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 28,
                                        child: sort == _sort
                                            ? const Icon(Icons.check, size: 18)
                                            : null,
                                      ),
                                      Text(_sortLabel(l10n, sort)),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      PopupMenuButton<String>(
                        key: const ValueKey('space_overflow_menu'),
                        onSelected: (value) {
                          if (value == 'locations') {
                            context.push('/spaces/${space.id}/locations');
                          }
                          if (value == 'edit') {
                            context.push('/spaces/${space.id}/edit');
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            key: const ValueKey(
                              'space_manage_locations_menu_item',
                            ),
                            value: 'locations',
                            child: Text(l10n.manageLocations),
                          ),
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(l10n.editSpace),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                body: _buildBody(space, activeIdentity, gridView),
                floatingActionButton: _selectionMode
                    ? null
                    : hideItemTools
                    ? FloatingActionButton.extended(
                        key: const ValueKey('space_add_location_fab'),
                        onPressed: () =>
                            context.push('/spaces/${space.id}/locations/add'),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: Text(l10n.addLocation),
                      )
                    : FloatingActionButton.extended(
                        key: const ValueKey('space_add_item_fab'),
                        onPressed: () => _addItem(space),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.addItem),
                      ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBody(
    Space space,
    String? identity,
    bool gridView,
  ) => BlocBuilder<LocationBloc, LocationState>(
    builder: (context, locationState) {
      final l10n = AppLocalizations.of(context);
      if (locationState is! LocationsLoaded) {
        return const Center(child: CircularProgressIndicator());
      }
      final locations = locationState.locations
          .where((location) => location.spaceId == space.id)
          .toList();
      if (_locationId != null &&
          !locations.any((location) => location.id == _locationId)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _locationId = null);
        });
      }
      if (_focusedLocationId != null &&
          !locations.any((location) => location.id == _focusedLocationId)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _focusedLocationId = null);
        });
      }
      return BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, categoryState) {
          final categories = categoryState is CategoriesLoaded
              ? categoryState.categories
              : <Category>[];
          return BlocBuilder<ItemBloc, ItemState>(
            builder: (context, itemState) {
              if (itemState is ItemLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (itemState is ItemError) {
                return EmptyState(
                  icon: Icons.error_outline,
                  message: itemState.message,
                  actionLabel: l10n.retry,
                  onAction: () => context.read<ItemBloc>().add(LoadItems()),
                );
              }
              if (itemState is! ItemsLoaded) return const SizedBox.shrink();
              final spaceLocationIds = locations
                  .map((location) => location.id)
                  .toSet();
              var items = itemState.items
                  .where((item) => spaceLocationIds.contains(item.locationId))
                  .toList();
              if (identity != null) {
                items = items
                    .where((item) => item.identity == identity)
                    .toList();
              }
              if (context.useSplitLayout) {
                final filteredItems = _filterItems(
                  items,
                  locations,
                  categories,
                );
                _selectedIds.removeWhere(
                  (id) => !filteredItems.any((item) => item.id == id),
                );
                return _buildDesktopSplitBody(
                  space: space,
                  allSpaceItems: items,
                  filteredItems: filteredItems,
                  locations: locations,
                  categories: categories,
                  gridView: gridView,
                );
              }
              if (_browseMode == _SpaceBrowseMode.location) {
                if (_focusedLocationId == null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModeToggle(l10n),
                      Expanded(
                        child: _buildLocationsGrid(space, locations, items),
                      ),
                    ],
                  );
                }
                final focusedLocation = locations
                    .where((location) => location.id == _focusedLocationId)
                    .firstOrNull;
                final locationItems = items
                    .where((item) => item.locationId == _focusedLocationId)
                    .toList();
                _selectedIds.removeWhere(
                  (id) => !locationItems.any((item) => item.id == id),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildModeToggle(l10n),
                    if (focusedLocation != null)
                      _buildFocusedLocationHeader(space, focusedLocation, l10n),
                    Expanded(
                      child: _buildItems(
                        locationItems,
                        locations,
                        categories,
                        gridView,
                        showCategoryChips: false,
                        emptyMessageOverride: l10n.noItemsAtLocation,
                      ),
                    ),
                  ],
                );
              }
              final filteredItems = _filterItems(items, locations, categories);
              _selectedIds.removeWhere(
                (id) => !filteredItems.any((item) => item.id == id),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModeToggle(l10n),
                  Expanded(
                    child: _buildItems(
                      filteredItems,
                      locations,
                      categories,
                      gridView,
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    },
  );

  List<Item> _filterItems(
    List<Item> items,
    List<Location> locations,
    List<Category> categories,
  ) {
    final selectedCategory = _childCategoryId ?? _rootCategoryId;
    final categoryIds = selectedCategory == null
        ? <String>{}
        : _descendants(
            selectedCategory,
            categories,
            (value) => value.id,
            (value) => value.parentId,
          );
    return items.where((item) {
      if (_uncategorized && item.categoryId != null) return false;
      if (!_uncategorized &&
          selectedCategory != null &&
          !categoryIds.contains(item.categoryId)) {
        return false;
      }
      return _locationId == null || item.locationId == _locationId;
    }).toList();
  }

  void _sortItems(List<Item> items) {
    switch (_sort) {
      case _SpaceItemSort.updated:
        items.sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
      case _SpaceItemSort.name:
        items.sort(
          (left, right) => compareNames(
            leftName: left.name,
            leftId: left.id,
            rightName: right.name,
            rightId: right.id,
          ),
        );
      case _SpaceItemSort.quantity:
        items.sort((left, right) {
          final byQuantity = right.quantity.compareTo(left.quantity);
          return byQuantity != 0
              ? byQuantity
              : compareNames(
                  leftName: left.name,
                  leftId: left.id,
                  rightName: right.name,
                  rightId: right.id,
                );
        });
      case _SpaceItemSort.expiry:
        items.sort((left, right) {
          final byExpiry = (left.expiryDate ?? DateTime(9999)).compareTo(
            right.expiryDate ?? DateTime(9999),
          );
          return byExpiry != 0
              ? byExpiry
              : compareNames(
                  leftName: left.name,
                  leftId: left.id,
                  rightName: right.name,
                  rightId: right.id,
                );
        });
    }
  }

  Widget _buildModeToggle(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
    child: SizedBox(
      width: double.infinity,
      child: SegmentedButton<_SpaceBrowseMode>(
        key: const ValueKey('space_browse_mode_toggle'),
        segments: [
          ButtonSegment(
            value: _SpaceBrowseMode.category,
            icon: const Icon(Icons.category_outlined, size: 18),
            label: Text(l10n.viewByCategory),
          ),
          ButtonSegment(
            value: _SpaceBrowseMode.location,
            icon: const Icon(Icons.place_outlined, size: 18),
            label: Text(l10n.viewByLocation),
          ),
        ],
        selected: {_browseMode},
        onSelectionChanged: (selection) => setState(() {
          _browseMode = selection.first;
          _focusedLocationId = null;
          _clearSelection();
        }),
      ),
    ),
  );

  Widget _buildFocusedLocationHeader(
    Space space,
    Location location,
    AppLocalizations l10n,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
    child: Row(
      children: [
        ActionChip(
          key: const ValueKey('space_back_to_locations_chip'),
          avatar: const Icon(Icons.arrow_back, size: 16),
          label: Text(l10n.allLocations),
          onPressed: () => setState(() {
            _focusedLocationId = null;
            _clearSelection();
          }),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            location.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.editLocation,
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: () =>
              context.push('/spaces/${space.id}/${location.id}/edit'),
        ),
      ],
    ),
  );

  Widget _buildLocationsGrid(
    Space space,
    List<Location> locations,
    List<Item> spaceItems,
  ) {
    final l10n = AppLocalizations.of(context);
    final sortedLocations = List<Location>.of(locations)
      ..sort(
        (left, right) => compareNames(
          leftName: left.name,
          leftId: left.id,
          rightName: right.name,
          rightId: right.id,
        ),
      );
    final itemCounts = <String, int>{};
    for (final item in spaceItems) {
      itemCounts[item.locationId] = (itemCounts[item.locationId] ?? 0) + 1;
    }

    if (sortedLocations.isEmpty) {
      return EmptyState(
        icon: Icons.place_outlined,
        message: l10n.noLocations,
        actionLabel: l10n.addLocation,
        onAction: () => context.push('/spaces/${space.id}/locations/add'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Text(
            l10n.locationsCount(sortedLocations.length),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 210,
              childAspectRatio: .82,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: sortedLocations.length,
            itemBuilder: (_, index) {
              final location = sortedLocations[index];
              final count = itemCounts[location.id] ?? 0;
              return _SpaceLocationCard(
                key: ValueKey('space_location_card_${location.id}'),
                location: location,
                itemCountLabel: l10n.itemsCount(count),
                onTap: () => setState(() {
                  _focusedLocationId = location.id;
                  _clearSelection();
                }),
                onMore: () => _showLocationMenu(space, location),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showLocationMenu(Space space, Location location) {
    final l10n = AppLocalizations.of(context);
    showAdaptiveSheet(
      context: context,
      title: location.name,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.editLocation),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push('/spaces/${space.id}/${location.id}/edit');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: Text(
                l10n.deleteLocation,
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () async {
                Navigator.pop(sheetContext);
                final confirmed = await showConfirmDialog(
                  context,
                  title: l10n.deleteLocation,
                  message: l10n.deleteLocationConfirm,
                  confirmText: l10n.delete,
                );
                if (confirmed == true && mounted) {
                  context.read<LocationBloc>().add(DeleteLocation(location.id));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItems(
    List<Item> items,
    List<Location> locations,
    List<Category> categories,
    bool gridView, {
    bool showCategoryChips = true,
    String? emptyMessageOverride,
  }) {
    final l10n = AppLocalizations.of(context);
    _sortItems(items);
    final roots =
        categories.where((category) => category.parentId == null).toList()
          ..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          );
    final imagesByItem = context.read<ItemImageRepository>().groupByItemId();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showCategoryChips)
          _CategoryFilters(
            roots: roots,
            rootId: _rootCategoryId,
            uncategorized: _uncategorized,
            allLabel: l10n.allCategories,
            uncategorizedLabel: l10n.uncategorized,
            onAll: () => setState(_selectAllCategories),
            onUncategorized: () => setState(_selectUncategorized),
            onRoot: (id) => setState(() {
              _rootCategoryId = id;
              _childCategoryId = null;
              _uncategorized = false;
              _clearSelection();
            }),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Row(
            children: [
              Text(l10n.items, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(width: 8),
              Text(
                l10n.itemsCount(items.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              if (_selectionMode)
                TextButton(
                  onPressed: items.isEmpty
                      ? null
                      : () => setState(() {
                          if (_selectedIds.length == items.length) {
                            _selectedIds.clear();
                          } else {
                            _selectedIds
                              ..clear()
                              ..addAll(items.map((item) => item.id));
                          }
                        }),
                  child: Text(l10n.selectAll),
                ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: emptyMessageOverride ?? _emptyMessage(l10n),
                )
              : gridView
              ? GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 190,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .76,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, index) => _SpaceItemGridTile(
                    item: items[index],
                    imagePath:
                        imagesByItem[items[index].id]?.firstOrNull?.filePath,
                    locationPath: _locationPath(
                      items[index].locationId,
                      locations,
                    ),
                    categoryLabel: _categoryLabel(
                      items[index].categoryId,
                      categories,
                    ),
                    selected: _selectedIds.contains(items[index].id),
                    selectionMode: _selectionMode,
                    onTap: () => _tapItem(items[index].id),
                    onLongPress: () => _selectItem(items[index].id),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return ItemCard(
                      itemId: item.id,
                      name: item.name,
                      quantity: item.quantity,
                      isFrequent: item.isFrequent,
                      expiryDate: item.expiryDate,
                      locationPath: _locationPath(item.locationId, locations),
                      categoryLabel: _categoryLabel(
                        item.categoryId,
                        categories,
                      ),
                      images: imagesByItem[item.id] ?? const [],
                      selected: _selectedIds.contains(item.id),
                      selectionMode: _selectionMode,
                      onSelectionChanged: (_) => _selectItem(item.id),
                      onLongPress: () => _selectItem(item.id),
                      onTap: () => _tapItem(item.id),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _emptyMessage(AppLocalizations l10n) {
    if (_locationId != null) return l10n.noItemsAtLocation;
    if (_uncategorized || _rootCategoryId != null) {
      return l10n.noItemsInCategory;
    }
    return l10n.noItems;
  }

  void _tapItem(String id) =>
      _selectionMode ? _selectItem(id) : context.push('/items/$id');

  void _selectItem(String id) => setState(() {
    _selectionMode = true;
    _selectedIds.contains(id) ? _selectedIds.remove(id) : _selectedIds.add(id);
  });

  void _clearSelection() {
    _selectionMode = false;
    _selectedIds.clear();
  }

  void _selectAllCategories() {
    _rootCategoryId = null;
    _childCategoryId = null;
    _uncategorized = false;
    _clearSelection();
  }

  void _selectUncategorized() {
    _rootCategoryId = null;
    _childCategoryId = null;
    _uncategorized = true;
    _clearSelection();
  }

  Future<void> _showLocationFilter(Space space) async {
    final state = context.read<LocationBloc>().state;
    if (state is! LocationsLoaded) return;
    final locations =
        state.locations
            .where((location) => location.spaceId == space.id)
            .toList()
          ..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          );
    final result = await showAdaptiveSheet<_LocationFilterResult>(
      context: context,
      title: AppLocalizations.of(context).locationFilter,
      showDragHandle: true,
      builder: (context) => _LocationFilterSheet(
        locations: locations,
        selectedId: _locationId,
        allLabel: AppLocalizations.of(context).allLocations,
        pathFor: (location) =>
            _locationPath(location.id, locations) ?? location.name,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _locationId = result.locationId;
      _clearSelection();
    });
  }

  Future<void> _moveSelected() async {
    final locationState = context.read<LocationBloc>().state;
    final spaceState = context.read<SpaceBloc>().state;
    if (locationState is! LocationsLoaded || spaceState is! SpacesLoaded) {
      return;
    }
    final destination = await showAdaptiveSheet<String>(
      context: context,
      title: AppLocalizations.of(context).moveToLocation,
      showDragHandle: true,
      builder: (context) => _MoveDestinationSheet(
        locations: locationState.locations,
        spaces: spaceState.spaces,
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

  Future<void> _showChildCategoryFilter(List<Category> children) async {
    children.sort(
      (left, right) => compareNames(
        leftName: left.name,
        leftId: left.id,
        rightName: right.name,
        rightId: right.id,
      ),
    );
    final result = await showAdaptiveSheet<_CategoryFilterResult>(
      context: context,
      title: AppLocalizations.of(context).categories,
      showDragHandle: true,
      builder: (context) => _ChildCategoryFilterSheet(
        categories: children,
        selectedId: _childCategoryId,
        allLabel: AppLocalizations.of(context).allInCategory,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _childCategoryId = result.categoryId;
      _clearSelection();
    });
  }

  Future<void> _deleteSelected() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteItemsTitle(_selectedIds.length)),
        content: Text(l10n.deleteItemsMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<ItemBloc>().add(DeleteItems(_selectedIds.toList()));
    }
  }

  Widget _buildDesktopSplitBody({
    required Space space,
    required List<Item> allSpaceItems,
    required List<Item> filteredItems,
    required List<Location> locations,
    required List<Category> categories,
    required bool gridView,
  }) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final sortedLocations = List<Location>.of(locations)
      ..sort(
        (left, right) => compareNames(
          leftName: left.name,
          leftId: left.id,
          rightName: right.name,
          rightId: right.id,
        ),
      );
    final locationCounts = <String, int>{};
    for (final item in allSpaceItems) {
      locationCounts[item.locationId] =
          (locationCounts[item.locationId] ?? 0) + 1;
    }

    final rootCategories =
        categories.where((category) => category.parentId == null).toList()
          ..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          );
    final uncategorizedCount = allSpaceItems
        .where((item) => item.categoryId == null)
        .length;
    final hasAnyFilter =
        _locationId != null ||
        _rootCategoryId != null ||
        _childCategoryId != null ||
        _uncategorized;

    final activeLocationName = _locationId == null
        ? null
        : locations.where((l) => l.id == _locationId).firstOrNull?.name;
    final activeCategoryName = _uncategorized
        ? l10n.uncategorized
        : (_childCategoryId ?? _rootCategoryId) == null
        ? null
        : categories
              .where((c) => c.id == (_childCategoryId ?? _rootCategoryId))
              .firstOrNull
              ?.name;

    return Row(
      children: [
        Container(
          key: const ValueKey('space_desktop_sidebar'),
          width: 264,
          color: colors.surfaceContainerLow,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              _SidebarFilterTile(
                key: const ValueKey('space_sidebar_all_items'),
                icon: Icons.inventory_2_outlined,
                label: l10n.allCategories,
                count: allSpaceItems.length,
                selected: !hasAnyFilter,
                onTap: () => setState(() {
                  _locationId = null;
                  _selectAllCategories();
                }),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Text(
                      l10n.locations,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.addLocation,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.add, size: 18),
                      onPressed: () =>
                          context.push('/spaces/${space.id}/locations/add'),
                    ),
                    IconButton(
                      tooltip: l10n.manageLocations,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.tune, size: 16),
                      onPressed: () =>
                          context.push('/spaces/${space.id}/locations'),
                    ),
                  ],
                ),
              ),
              if (sortedLocations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    l10n.noLocations,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ...sortedLocations.map((loc) {
                  final selected = _locationId == loc.id;
                  return _SidebarFilterTile(
                    key: ValueKey('space_sidebar_location_${loc.id}'),
                    icon: loc.icon != null
                        ? IconPicker.iconForCodePoint(loc.icon!)
                        : Icons.place_outlined,
                    label: loc.name,
                    count: locationCounts[loc.id] ?? 0,
                    selected: selected,
                    onTap: () => setState(() {
                      _locationId = selected ? null : loc.id;
                      _clearSelection();
                    }),
                  );
                }),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
                child: Text(
                  l10n.categories,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ...rootCategories.expand((root) {
                final children =
                    categories.where((c) => c.parentId == root.id).toList()
                      ..sort(
                        (left, right) => compareNames(
                          leftName: left.name,
                          leftId: left.id,
                          rightName: right.name,
                          rightId: right.id,
                        ),
                      );
                final rootDesc = _descendants(
                  root.id,
                  categories,
                  (c) => c.id,
                  (c) => c.parentId,
                );
                final rootCount = allSpaceItems
                    .where((item) => rootDesc.contains(item.categoryId))
                    .length;
                final rootSelected =
                    !_uncategorized &&
                    _rootCategoryId == root.id &&
                    _childCategoryId == null;
                return [
                  _SidebarFilterTile(
                    key: ValueKey('space_sidebar_category_${root.id}'),
                    icon: Icons.folder_outlined,
                    label: root.name,
                    count: rootCount,
                    selected: rootSelected,
                    onTap: () => setState(() {
                      if (rootSelected) {
                        _selectAllCategories();
                      } else {
                        _uncategorized = false;
                        _rootCategoryId = root.id;
                        _childCategoryId = null;
                        _clearSelection();
                      }
                    }),
                  ),
                  ...children.map((child) {
                    final childDesc = _descendants(
                      child.id,
                      categories,
                      (c) => c.id,
                      (c) => c.parentId,
                    );
                    final childCount = allSpaceItems
                        .where((item) => childDesc.contains(item.categoryId))
                        .length;
                    final childSelected =
                        !_uncategorized && _childCategoryId == child.id;
                    return _SidebarFilterTile(
                      key: ValueKey('space_sidebar_category_${child.id}'),
                      icon: Icons.subdirectory_arrow_right,
                      label: child.name,
                      count: childCount,
                      selected: childSelected,
                      indent: 14,
                      onTap: () => setState(() {
                        if (childSelected) {
                          _childCategoryId = null;
                        } else {
                          _uncategorized = false;
                          _rootCategoryId = root.id;
                          _childCategoryId = child.id;
                        }
                        _clearSelection();
                      }),
                    );
                  }),
                ];
              }),
              _SidebarFilterTile(
                key: const ValueKey('space_sidebar_uncategorized'),
                icon: Icons.label_off_outlined,
                label: l10n.uncategorized,
                count: uncategorizedCount,
                selected: _uncategorized,
                onTap: () => setState(() {
                  if (_uncategorized) {
                    _selectAllCategories();
                  } else {
                    _selectUncategorized();
                  }
                }),
              ),
            ],
          ),
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: colors.outlineVariant.withAlpha(120),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasAnyFilter)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (activeLocationName != null)
                        InputChip(
                          avatar: const Icon(Icons.place_outlined, size: 16),
                          label: Text(activeLocationName),
                          onDeleted: () => setState(() {
                            _locationId = null;
                            _clearSelection();
                          }),
                        ),
                      if (activeCategoryName != null)
                        InputChip(
                          avatar: const Icon(Icons.category_outlined, size: 16),
                          label: Text(activeCategoryName),
                          onDeleted: () => setState(_selectAllCategories),
                        ),
                      Text(
                        l10n.itemsCount(filteredItems.length),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _buildItems(
                  filteredItems,
                  locations,
                  categories,
                  gridView,
                  showCategoryChips: false,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _addItem(Space space) {
    if (_locationId != null) {
      context.push('/items/add', extra: _locationId);
      return;
    }
    if (_browseMode == _SpaceBrowseMode.location &&
        _focusedLocationId != null) {
      context.push('/items/add', extra: _focusedLocationId);
      return;
    }
    final locations = context.read<LocationBloc>().state;
    if (locations is! LocationsLoaded) return;
    final spaceLocations = locations.locations
        .where((location) => location.spaceId == space.id)
        .toList();
    if (spaceLocations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).noLocationsInSpace),
        ),
      );
      return;
    }
    spaceLocations.sort(
      (left, right) => compareNames(
        leftName: left.name,
        leftId: left.id,
        rightName: right.name,
        rightId: right.id,
      ),
    );
    final fallback = spaceLocations.first;
    context.push('/items/add', extra: fallback.id);
  }

  String? _locationPath(String id, List<Location> locations) =>
      locations.where((location) => location.id == id).firstOrNull?.name;

  String? _categoryLabel(String? id, List<Category> categories) => id == null
      ? null
      : categories.where((category) => category.id == id).firstOrNull?.name;

  Set<String> _descendants<T>(
    String root,
    List<T> values,
    String Function(T) id,
    String? Function(T) parentId,
  ) {
    final result = <String>{};
    void collect(String current) {
      if (!result.add(current)) return;
      for (final value in values.where((value) => parentId(value) == current)) {
        collect(id(value));
      }
    }

    collect(root);
    return result;
  }
}

enum _SpaceItemSort { updated, name, quantity, expiry }

String _sortLabel(AppLocalizations l10n, _SpaceItemSort sort) => switch (sort) {
  _SpaceItemSort.updated => l10n.recentlyUpdated,
  _SpaceItemSort.name => l10n.sortByName,
  _SpaceItemSort.quantity => l10n.sortByQuantity,
  _SpaceItemSort.expiry => l10n.expiryDate,
};

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.roots,
    required this.rootId,
    required this.uncategorized,
    required this.allLabel,
    required this.uncategorizedLabel,
    required this.onAll,
    required this.onUncategorized,
    required this.onRoot,
  });
  final List<Category> roots;
  final String? rootId;
  final bool uncategorized;
  final String allLabel;
  final String uncategorizedLabel;
  final VoidCallback onAll;
  final VoidCallback onUncategorized;
  final ValueChanged<String> onRoot;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
    child: Row(
      children: [
        ChoiceChip(
          label: Text(allLabel),
          selected: rootId == null && !uncategorized,
          onSelected: (_) => onAll(),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: Text(uncategorizedLabel),
          selected: uncategorized,
          onSelected: (_) => onUncategorized(),
        ),
        ...roots.expand(
          (category) => [
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(category.name),
              selected: category.id == rootId && !uncategorized,
              onSelected: (_) => onRoot(category.id),
            ),
          ],
        ),
      ],
    ),
  );
}

class _LocationFilterResult {
  const _LocationFilterResult(this.locationId);

  final String? locationId;
}

class _CategoryFilterResult {
  const _CategoryFilterResult(this.categoryId);

  final String? categoryId;
}

class _ChildCategoryFilterSheet extends StatelessWidget {
  const _ChildCategoryFilterSheet({
    required this.categories,
    required this.selectedId,
    required this.allLabel,
  });

  final List<Category> categories;
  final String? selectedId;
  final String allLabel;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        ListTile(
          leading: const Icon(Icons.clear),
          title: Text(allLabel),
          selected: selectedId == null,
          onTap: () =>
              Navigator.pop(context, const _CategoryFilterResult(null)),
        ),
        ...categories.map(
          (category) => ListTile(
            leading: const Icon(Icons.subdirectory_arrow_right),
            title: Text(category.name),
            selected: category.id == selectedId,
            trailing: category.id == selectedId
                ? const Icon(Icons.check)
                : null,
            onTap: () =>
                Navigator.pop(context, _CategoryFilterResult(category.id)),
          ),
        ),
      ],
    ),
  );
}

class _LocationFilterSheet extends StatelessWidget {
  const _LocationFilterSheet({
    required this.locations,
    required this.selectedId,
    required this.allLabel,
    required this.pathFor,
  });
  final List<Location> locations;
  final String? selectedId;
  final String allLabel;
  final String Function(Location) pathFor;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        ListTile(
          leading: const Icon(Icons.clear),
          title: Text(allLabel),
          selected: selectedId == null,
          onTap: () =>
              Navigator.pop(context, const _LocationFilterResult(null)),
        ),
        ...locations.map(
          (location) => ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(pathFor(location)),
            selected: location.id == selectedId,
            trailing: location.id == selectedId
                ? const Icon(Icons.check)
                : null,
            onTap: () =>
                Navigator.pop(context, _LocationFilterResult(location.id)),
          ),
        ),
      ],
    ),
  );
}

class _MoveDestinationSheet extends StatelessWidget {
  const _MoveDestinationSheet({required this.locations, required this.spaces});
  final List<Location> locations;
  final List<Space> spaces;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children:
          (List.of(spaces)..sort(
                (left, right) => compareNames(
                  leftName: left.name,
                  leftId: left.id,
                  rightName: right.name,
                  rightId: right.id,
                ),
              ))
              .expand((space) {
                final inSpace =
                    locations
                        .where((location) => location.spaceId == space.id)
                        .toList()
                      ..sort(
                        (left, right) => compareNames(
                          leftName: left.name,
                          leftId: left.id,
                          rightName: right.name,
                          rightId: right.id,
                        ),
                      );
                return [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Text(
                      space.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ...inSpace.map(
                    (location) => ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(
                        '${space.name} > ${_path(location, inSpace)}',
                      ),
                      onTap: () => Navigator.pop(context, location.id),
                    ),
                  ),
                ];
              })
              .toList(),
    ),
  );
  String _path(Location location, List<Location> locations) => location.name;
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
        ...(List.of(categories)..sort(
              (left, right) => compareNames(
                leftName: _path(left),
                leftId: left.id,
                rightName: _path(right),
                rightId: right.id,
              ),
            ))
            .map(
              (category) => ListTile(
                leading: Icon(
                  category.parentId == null
                      ? Icons.folder_outlined
                      : Icons.subdirectory_arrow_right,
                ),
                title: Text(_path(category)),
                onTap: () => Navigator.pop(
                  context,
                  _CategoryDestinationResult(category.id),
                ),
              ),
            ),
      ],
    ),
  );

  String _path(Category category) {
    final byId = {for (final value in categories) value.id: value};
    final parts = <String>[];
    final seen = <String>{};
    Category? current = category;
    while (current != null && seen.add(current.id)) {
      parts.insert(0, current.name);
      current = current.parentId == null ? null : byId[current.parentId];
    }
    return parts.join(' > ');
  }
}

class _CategoryDestinationResult {
  const _CategoryDestinationResult(this.categoryId);

  final String? categoryId;
}

class _SpaceItemGridTile extends StatelessWidget {
  const _SpaceItemGridTile({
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
                    maxLines: 1,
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

class _SpaceLocationCard extends StatelessWidget {
  const _SpaceLocationCard({
    super.key,
    required this.location,
    required this.itemCountLabel,
    required this.onTap,
    required this.onMore,
  });

  final Location location;
  final String itemCountLabel;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = location.color == null
        ? colors.primary
        : Color(location.color!);
    final iconData = location.icon == null
        ? Icons.place_outlined
        : IconPicker.iconForCodePoint(location.icon!);
    final photoFile = location.photoPath == null
        ? null
        : File(location.photoPath!);
    final hasPhoto = photoFile != null && photoFile.existsSync();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onMore,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  hasPhoto
                      ? Image.file(
                          photoFile,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _placeholder(tint, iconData),
                        )
                      : _placeholder(tint, iconData),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: colors.surface.withAlpha(215),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onMore,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.more_horiz,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    itemCountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(Color tint, IconData iconData) => ColoredBox(
    color: tint.withAlpha(26),
    child: Center(child: Icon(iconData, size: 38, color: tint)),
  );
}

class _SidebarFilterTile extends StatelessWidget {
  const _SidebarFilterTile({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.indent = 0,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(left: indent, bottom: 2),
      child: Material(
        color: selected ? colors.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected
                      ? colors.onSecondaryContainer
                      : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selected
                          ? colors.onSecondaryContainer
                          : colors.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
