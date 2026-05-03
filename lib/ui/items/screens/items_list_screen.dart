import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../data/models/item.dart';
import '../../../data/models/tag.dart';
import '../../../data/models/location.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../home/screens/widgets/item_card.dart';

class ItemsListScreen extends StatefulWidget {
  const ItemsListScreen({super.key});
  @override
  State<ItemsListScreen> createState() => _ItemsListScreenState();
}

class _ItemsListScreenState extends State<ItemsListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final activeIdentity = settingsState is SettingsLoaded
            ? settingsState.settings.activeIdentity
            : null;

        return Scaffold(
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  key: const ValueKey('item_search_field'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                              context.read<ItemBloc>().add(LoadItems());
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                    context.read<ItemBloc>().add(SearchItems(value));
                  },
                ),
              ),
              Expanded(
                child: BlocBuilder<ItemBloc, ItemState>(
                  builder: (context, state) {
                    if (state is ItemLoading) return const Center(child: CircularProgressIndicator());
                    if (state is ItemsLoaded) {
                      var items = state.isFiltered ? state.filteredItems : state.items;
                      if (activeIdentity != null) {
                        items = items.where((i) => i.identity == activeIdentity).toList();
                      }
                      if (items.isEmpty) {
                        return EmptyState(
                          icon: Icons.search_off,
                          message: _searchQuery.isNotEmpty ? l10n.noResults : l10n.noItems,
                        );
                      }
                      return BlocBuilder<TagBloc, TagState>(
                        builder: (context, tagState) {
                          final allTags = tagState is TagsLoaded ? tagState.tags : <Tag>[];
                          return BlocBuilder<LocationBloc, LocationState>(
                            builder: (context, locState) {
                              final allLocs = locState is LocationsLoaded ? locState.locations : <Location>[];
                              return GridView.builder(
                                padding: const EdgeInsets.all(10),
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 200,                               childAspectRatio: 0.85,
                                  crossAxisSpacing: 10, mainAxisSpacing: 10,
                                ),
                                itemCount: items.length,
                                itemBuilder: (_, i) {
                                  final item = items[i];
                                  final loc = allLocs.where((l) => l.id == item.locationId).firstOrNull;
                                  final tagNames_ = allTags.where((t) => item.tags.contains(t.id)).map((t) => t.name).toList();
                                  return ItemCard(
                                    itemId: item.id, name: item.name, quantity: item.quantity,
                                    isFrequent: item.isFrequent, expiryDate: item.expiryDate,
                                    tagNames: tagNames_, locationPath: loc != null ? _buildPath(allLocs, loc.id) : null,
                                    identityName: item.identity,
                                    onTap: () => context.push('/items/${item.id}'),
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'add_item',
            key: const ValueKey('add_item_fab'),
            onPressed: () => context.push('/items/add'), child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  String _buildPath(List<Location> locs, String id) {
    final parts = <String>[];
    String? cur = id;
    while (cur != null) {
      final c = cur;
      final l = locs.where((ll) => ll.id == c).firstOrNull;
      if (l == null) break;
      parts.insert(0, l.name);
      cur = l.parentId;
    }
    return parts.join(' > ');
  }
}
