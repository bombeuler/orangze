import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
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
import '../../../core/utils/sort_utils.dart';
import '../../../l10n/l10n.dart';
import '../widgets/item_thumbnail.dart';
import '../widgets/adaptive_sheet.dart';
import '../widgets/responsive_layout.dart';

class ItemMultiSelectPickerScreen extends StatefulWidget {
  const ItemMultiSelectPickerScreen({
    super.key,
    required this.identity,
    required this.initialSelection,
    required this.title,
  });

  final String identity;
  final Set<String> initialSelection;
  final String title;

  @override
  State<ItemMultiSelectPickerScreen> createState() =>
      _ItemMultiSelectPickerScreenState();
}

class _ItemMultiSelectPickerScreenState
    extends State<ItemMultiSelectPickerScreen> {
  late final Set<String> _selected = {...widget.initialSelection};
  final _searchController = TextEditingController();
  final _primaryImages = <String, ItemImage>{};
  final _tagIds = <String>{};
  String? _locationId;
  String? _categoryId;
  var _selectedOnly = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _primaryImages.addAll(
      context.read<ItemImageRepository>().primaryByItemId(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ItemBloc, ItemState>(
      builder: (context, itemState) {
        final l10n = AppLocalizations.of(context);
        final allItems = itemState is ItemsLoaded
            ? itemState.items
                  .where((item) => item.identity == widget.identity)
                  .toList()
            : <Item>[];
        final locations = _locations(context);
        final categories = _categories(context);
        final tags = _tags(context);
        final spaces = _spaces(context);
        final filtered = _filterItems(allItems, locations, categories);
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, _selected),
                child: Text(l10n.doneSelection(_selected.length)),
              ),
            ],
          ),
          body: CenteredContentContainer(
            maxWidth: 860,
            child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchItemsAndNotes,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
              _Filters(
                locationLabel: _locationId == null
                    ? null
                    : _locationPath(_locationId!, locations, spaces),
                categoryLabel: _categoryId == null
                    ? null
                    : _categoryPath(_categoryId!, categories),
                selectedOnly: _selectedOnly,
                tagIds: _tagIds,
                tags: tags,
                onSelectLocation: () => _chooseLocation(locations, spaces),
                onSelectCategory: () => _chooseCategory(categories),
                onToggleTag: (id) => setState(() {
                  _tagIds.contains(id) ? _tagIds.remove(id) : _tagIds.add(id);
                }),
                onToggleSelectedOnly: () =>
                    setState(() => _selectedOnly = !_selectedOnly),
                onClear: () => setState(() {
                  _locationId = null;
                  _categoryId = null;
                  _tagIds.clear();
                  _selectedOnly = false;
                }),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text(l10n.noMatchingItems))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final item = filtered[index];
                          final selected = _selected.contains(item.id);
                          return CheckboxListTile(
                            value: selected,
                            secondary: ItemThumbnail(
                              imagePath: _primaryImages[item.id]?.filePath,
                              label: item.name,
                              colorSeed: item.categoryId ?? item.name,
                            ),
                            title: Text(item.name),
                            subtitle: Text(
                              [
                                _locationPath(
                                  item.locationId,
                                  locations,
                                  spaces,
                                ),
                                if (item.categoryId != null)
                                  _categoryPath(item.categoryId!, categories),
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onChanged: (checked) => setState(() {
                              checked == true
                                  ? _selected.add(item.id)
                                  : _selected.remove(item.id);
                            }),
                          );
                        },
                      ),
              ),
            ],
          ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () => Navigator.pop(context, _selected),
              child: Text(l10n.confirmItemSelection(_selected.length)),
            ),
          ),
        );
      },
    );
  }

  List<Item> _filterItems(
    List<Item> items,
    List<Location> locations,
    List<Category> categories,
  ) {
    final locationIds = _locationId == null
        ? null
        : _descendants(
            _locationId!,
            locations,
            (value) => value.id,
            (value) => value.parentId,
          );
    final categoryIds = _categoryId == null
        ? null
        : _descendants(
            _categoryId!,
            categories,
            (value) => value.id,
            (value) => value.parentId,
          );
    return items.where((item) {
      final matchesQuery =
          _query.isEmpty ||
          item.name.toLowerCase().contains(_query) ||
          (item.note?.toLowerCase().contains(_query) ?? false);
      return matchesQuery &&
          (locationIds == null || locationIds.contains(item.locationId)) &&
          (categoryIds == null || categoryIds.contains(item.categoryId)) &&
          (_tagIds.isEmpty || _tagIds.every(item.tags.contains)) &&
          (!_selectedOnly || _selected.contains(item.id));
    }).toList();
  }

  Future<void> _chooseLocation(
    List<Location> locations,
    List<Space> spaces,
  ) async {
    final selected = await showAdaptiveSheet<String>(
      context: context,
      title: AppLocalizations.of(context).selectLocation,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(AppLocalizations.of(context).allLocations),
            onTap: () => Navigator.pop(context),
          ),
          ...(List.of(locations)..sort(
                (left, right) => compareNames(
                  leftName: _locationPath(left.id, locations, spaces),
                  leftId: left.id,
                  rightName: _locationPath(right.id, locations, spaces),
                  rightId: right.id,
                ),
              ))
              .map(
                (location) => ListTile(
                  title: Text(_locationPath(location.id, locations, spaces)),
                  onTap: () => Navigator.pop(context, location.id),
                ),
              ),
        ],
      ),
    );
    if (mounted) setState(() => _locationId = selected);
  }

  Future<void> _chooseCategory(List<Category> categories) async {
    final selected = await showAdaptiveSheet<String>(
      context: context,
      title: AppLocalizations.of(context).selectCategory,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(AppLocalizations.of(context).allCategories),
            onTap: () => Navigator.pop(context),
          ),
          ...(List.of(categories)..sort(
                (left, right) => compareNames(
                  leftName: _categoryPath(left.id, categories),
                  leftId: left.id,
                  rightName: _categoryPath(right.id, categories),
                  rightId: right.id,
                ),
              ))
              .map(
                (category) => ListTile(
                  title: Text(_categoryPath(category.id, categories)),
                  onTap: () => Navigator.pop(context, category.id),
                ),
              ),
        ],
      ),
    );
    if (mounted) setState(() => _categoryId = selected);
  }

  List<Location> _locations(BuildContext context) {
    final state = context.watch<LocationBloc>().state;
    return state is LocationsLoaded
        ? (List.of(state.locations)..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          ))
        : <Location>[];
  }

  List<Category> _categories(BuildContext context) {
    final state = context.watch<CategoryBloc>().state;
    return state is CategoriesLoaded
        ? (List.of(state.categories)..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          ))
        : <Category>[];
  }

  List<Tag> _tags(BuildContext context) {
    final state = context.watch<TagBloc>().state;
    return state is TagsLoaded
        ? (List.of(state.tags)..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          ))
        : <Tag>[];
  }

  List<Space> _spaces(BuildContext context) {
    final state = context.watch<SpaceBloc>().state;
    return state is SpacesLoaded
        ? (List.of(state.spaces)..sort(
            (left, right) => compareNames(
              leftName: left.name,
              leftId: left.id,
              rightName: right.name,
              rightId: right.id,
            ),
          ))
        : <Space>[];
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.locationLabel,
    required this.categoryLabel,
    required this.selectedOnly,
    required this.tagIds,
    required this.tags,
    required this.onSelectLocation,
    required this.onSelectCategory,
    required this.onToggleTag,
    required this.onToggleSelectedOnly,
    required this.onClear,
  });

  final String? locationLabel;
  final String? categoryLabel;
  final bool selectedOnly;
  final Set<String> tagIds;
  final List<Tag> tags;
  final VoidCallback onSelectLocation;
  final VoidCallback onSelectCategory;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onToggleSelectedOnly;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Row(
      children: [
        ActionChip(
          label: Text(locationLabel ?? AppLocalizations.of(context).locations),
          avatar: const Icon(Icons.place_outlined),
          onPressed: onSelectLocation,
        ),
        const SizedBox(width: 8),
        ActionChip(
          label: Text(categoryLabel ?? AppLocalizations.of(context).categories),
          avatar: const Icon(Icons.category_outlined),
          onPressed: onSelectCategory,
        ),
        const SizedBox(width: 8),
        ...tags.map(
          (tag) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(tag.name),
              selected: tagIds.contains(tag.id),
              onSelected: (_) => onToggleTag(tag.id),
            ),
          ),
        ),
        FilterChip(
          label: Text(AppLocalizations.of(context).selectedOnly),
          selected: selectedOnly,
          onSelected: (_) => onToggleSelectedOnly(),
        ),
        TextButton(
          onPressed: onClear,
          child: Text(AppLocalizations.of(context).clearFilters),
        ),
      ],
    ),
  );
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
      if (parentId(value) != null &&
          result.contains(parentId(value)) &&
          result.add(id(value))) {
        changed = true;
      }
    }
  }
  return result;
}

String _locationPath(String id, List<Location> locations, List<Space> spaces) {
  final location = locations.where((value) => value.id == id).firstOrNull;
  if (location == null) return '';
  final space = spaces
      .where((value) => value.id == location.spaceId)
      .firstOrNull;
  return space == null ? location.name : '${space.name} > ${location.name}';
}

String _categoryPath(String id, List<Category> categories) {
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
