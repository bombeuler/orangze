import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../bloc/item/item_bloc.dart';
import '../../../../bloc/item/item_state.dart';
import '../../../../bloc/location/location_bloc.dart';
import '../../../../bloc/location/location_state.dart';
import '../../../../bloc/tag/tag_bloc.dart';
import '../../../../bloc/tag/tag_state.dart';
import '../../../../bloc/quick_record/quick_record_bloc.dart';
import '../../../../bloc/quick_record/quick_record_event.dart';
import '../../../../bloc/space/space_bloc.dart';
import '../../../../bloc/space/space_state.dart';
import '../../../../bloc/settings/settings_bloc.dart';
import '../../../../bloc/settings/settings_state.dart';
import '../../../../data/models/item.dart';
import '../../../../data/models/location.dart';
import '../../../../data/models/tag.dart';
import '../../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import 'widgets/item_card.dart';

class LocationDetailScreen extends StatefulWidget {
  final String locationId;
  const LocationDetailScreen({super.key, required this.locationId});
  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final activeIdentity = settingsState is SettingsLoaded
            ? settingsState.settings.activeIdentity
            : null;

        return BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locState) {
            final locations = locState is LocationsLoaded ? locState.locations : <Location>[];
            final breadcrumb = _buildBreadcrumb(locations, widget.locationId);
            final isRoot = breadcrumb.length <= 1;
            return Scaffold(
              appBar: AppBar(
                title: Text(isRoot ? l10n.items : breadcrumb.last),
                bottom: !isRoot ? PreferredSize(
                  preferredSize: const Size.fromHeight(36),
                  child: _BreadcrumbBar(parts: breadcrumb, onTap: (i) {
                    if (i < breadcrumb.length - 1) context.pop();
                  }),
                ) : null,
              ),
              body: locState is! LocationsLoaded
                  ? const Center(child: CircularProgressIndicator())
                  : BlocBuilder<ItemBloc, ItemState>(
                      builder: (context, itemState) {
                        if (itemState is! ItemsLoaded) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final allItems = itemState.items;
                        var items = allItems.where((i) => i.locationId == widget.locationId).toList();
                        if (activeIdentity != null) {
                          items = items.where((i) => i.identity == activeIdentity).toList();
                        }
                        final subLocs = locations.where((l) => l.parentId == widget.locationId).toList();
                        if (items.isEmpty && subLocs.isEmpty) {
                          return EmptyState(icon: Icons.inventory_2_outlined, message: l10n.noItems);
                        }
                        final tagState = context.read<TagBloc>().state;
                        final allTags = tagState is TagsLoaded ? tagState.tags : <Tag>[];
                        final locBreadcrumb = _buildBreadcrumb(locations, widget.locationId).join(' > ');
                        final total = subLocs.length + items.length;
                        return GridView.builder(
                          padding: const EdgeInsets.all(10),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 200, childAspectRatio: 0.85,
                            crossAxisSpacing: 10, mainAxisSpacing: 10,
                          ),
                          itemCount: total,
                          itemBuilder: (_, i) {
                            if (i < subLocs.length) {
                              final loc = subLocs[i];
                              return _SubLocationCard(
                                location: loc, allLocations: locations,
                                items: activeIdentity != null
                                    ? allItems.where((it) => it.identity == activeIdentity).toList()
                                    : allItems,
                                onTap: () => context.push('/spaces/${loc.spaceId}/${loc.id}'),
                              );
                            }
                            final item = items[i - subLocs.length];
                            final tagNames_ = allTags.where((t) => item.tags.contains(t.id)).map((t) => t.name).toList();
                            return ItemCard(
                              itemId: item.id, name: item.name, quantity: item.quantity,
                              isFrequent: item.isFrequent, expiryDate: item.expiryDate,
                              tagNames: tagNames_, locationPath: locBreadcrumb,
                              identityName: item.identity,
                              onTap: () => context.push('/items/${item.id}'),
                            );
                          },
                        );
                      },
                    ),
              floatingActionButton: FloatingActionButton(
                onPressed: () {
                  context.read<QuickRecordBloc>().add(SetLastUsedLocation(widget.locationId));
                  context.push('/items/add', extra: widget.locationId);
                },
                child: const Icon(Icons.add),
              ),
            );
          },
        );
      },
    );
  }

  List<String> _buildBreadcrumb(List<Location> allLocs, String locId) {
    final parts = <String>[];
    String? cur = locId;
    String? spaceId;
    while (cur != null) {
      final c = cur;
      final loc = allLocs.where((l) => l.id == c).firstOrNull;
      if (loc == null) break;
      parts.insert(0, loc.name);
      spaceId = loc.spaceId;
      cur = loc.parentId;
    }
    final ss = context.read<SpaceBloc>().state;
    if (ss is SpacesLoaded && spaceId != null) {
      final sp = ss.spaces.where((s) => s.id == spaceId).firstOrNull;
      if (sp != null) parts.insert(0, sp.name);
    }
    return parts;
  }
}

class _BreadcrumbBar extends StatelessWidget {
  final List<String> parts;
  final Function(int)? onTap;
  const _BreadcrumbBar({required this.parts, this.onTap});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: List.generate(parts.length * 2 - 1, (i) {
          if (i.isOdd) return Icon(Icons.chevron_right, size: 16, color: Theme.of(context).colorScheme.outline);
          final idx = i ~/ 2;
          return GestureDetector(
            onTap: idx == parts.length - 1 ? null : () => onTap?.call(idx),
            child: Text(parts[idx], style: TextStyle(fontSize: 13,
              fontWeight: idx == parts.length - 1 ? FontWeight.w600 : FontWeight.w400)),
          );
        }),
      ),
    );
  }
}

class _SubLocationCard extends StatelessWidget {
  final Location location;
  final List<Location> allLocations;
  final List<Item> items;
  final VoidCallback onTap;
  const _SubLocationCard({required this.location, required this.allLocations, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = location.color != null ? Color(location.color!) : colors.primary;
    final hasPhoto = location.photoPath != null;
    final hasChildren = allLocations.where((l) => l.parentId == location.id).isNotEmpty;

    int countRec(String id) {
      int c = items.where((i) => i.locationId == id).length;
      for (final ch in allLocations.where((l) => l.parentId == id)) c += countRec(ch.id);
      return c;
    }
    final total = countRec(location.id);

    return Card(
      clipBehavior: Clip.antiAlias, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.outlineVariant.withAlpha(80))),
      child: InkWell(onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 100,
            child: hasPhoto
                ? Image.file(File(location.photoPath!), fit: BoxFit.cover)
                : Container(color: color.withAlpha(20),
                    child: Center(child: Icon(hasChildren ? Icons.folder : Icons.inventory_2, size: 36, color: color.withAlpha(150))))),
          Padding(padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(location.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Row(children: [
                Text('$total items', style: TextStyle(fontSize: 11, color: colors.outline)),
                if (hasChildren) ...[
                  const SizedBox(width: 6),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(color: colors.tertiaryContainer, borderRadius: BorderRadius.circular(4)),
                      child: Text('sub', style: TextStyle(fontSize: 9, color: colors.onTertiaryContainer))),
                ],
              ]),
            ])),
        ]),
      ),
    );
  }
}
