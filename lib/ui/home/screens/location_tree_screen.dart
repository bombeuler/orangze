import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../bloc/location/location_bloc.dart';
import '../../../../bloc/location/location_event.dart';
import '../../../../bloc/location/location_state.dart';
import '../../../../bloc/space/space_bloc.dart';
import '../../../../bloc/space/space_state.dart';
import '../../../../bloc/item/item_bloc.dart';
import '../../../../bloc/item/item_state.dart';
import '../../../../bloc/settings/settings_bloc.dart';
import '../../../../bloc/settings/settings_state.dart';
import '../../../../data/models/location.dart';
import '../../../../data/models/item.dart';
import '../../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/confirm_dialog.dart';

class LocationTreeScreen extends StatefulWidget {
  final String spaceId;
  final String? parentId;
  const LocationTreeScreen({super.key, required this.spaceId, this.parentId});
  @override
  State<LocationTreeScreen> createState() => _LocationTreeScreenState();
}

class _LocationTreeScreenState extends State<LocationTreeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LocationBloc>().add(LoadLocations());
  }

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
            if (locState is! LocationsLoaded) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            final allLocs = locState.locations.where((l) => l.spaceId == widget.spaceId).toList();
            String? parentFilter = widget.parentId;
            final visibleLocs = allLocs.where((l) {
              if (parentFilter == null) return l.parentId == null;
              return l.parentId == parentFilter;
            }).toList();

            return Scaffold(
              appBar: AppBar(title: Text(_buildTitle(allLocs, parentFilter))),
              body: BlocBuilder<ItemBloc, ItemState>(
                builder: (context, itemState) {
                  var allItems = itemState is ItemsLoaded ? itemState.items : <Item>[];
                  if (activeIdentity != null) {
                    allItems = allItems.where((i) => i.identity == activeIdentity).toList();
                  }
                  if (visibleLocs.isEmpty) {
                    return EmptyState(icon: Icons.folder_open_outlined, message: l10n.noLocations);
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200, childAspectRatio: 0.85,
                      crossAxisSpacing: 10, mainAxisSpacing: 10,
                    ),
                    itemCount: visibleLocs.length,
                    itemBuilder: (_, index) {
                      final loc = visibleLocs[index];
                      final hasChildren = allLocs.where((l) => l.parentId == loc.id).isNotEmpty;
                      final count = _countRecursive(loc.id, allLocs, allItems);
                      return _LocationCard(
                        location: loc, hasChildren: hasChildren, itemCount: count,
                        onTap: () => context.push('/spaces/${widget.spaceId}/${loc.id}'),
                        onLongPress: () => _showMenu(loc),
                      );
                    },
                  );
                },
              ),
              floatingActionButton: FloatingActionButton(
                onPressed: () => context.push('/spaces/${widget.spaceId}/locations/add'),
                child: const Icon(Icons.add),
              ),
            );
          },
        );
      },
    );
  }

  int _countRecursive(String id, List<Location> locs, List<Item> items) {
    int c = items.where((i) => i.locationId == id).length;
    for (final ch in locs.where((l) => l.parentId == id)) c += _countRecursive(ch.id, locs, items);
    return c;
  }

  String _buildTitle(List<Location> locs, String? parentFilter) {
    final state = context.read<SpaceBloc>().state;
    final parts = <String>[];
    String? cur = parentFilter;
    String? spaceId;
    while (cur != null) {
      final c = cur;
      final loc = locs.where((l) => l.id == c).firstOrNull;
      if (loc == null) break;
      parts.insert(0, loc.name);
      spaceId = loc.spaceId;
      cur = loc.parentId;
    }
    if (state is SpacesLoaded && spaceId != null) {
      final sp = state.spaces.where((s) => s.id == spaceId).firstOrNull;
      if (sp != null) parts.insert(0, sp.name);
    }
    return parts.isNotEmpty ? parts.join(' > ') : AppLocalizations.of(context).locations;
  }

  void _showMenu(Location loc) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(leading: const Icon(Icons.edit), title: Text(l10n.editLocation),
          onTap: () { Navigator.pop(ctx); context.push('/spaces/${widget.spaceId}/${loc.id}/edit'); }),
        ListTile(leading: const Icon(Icons.add), title: const Text('Add sub-location'),
          onTap: () { Navigator.pop(ctx); context.push('/spaces/${widget.spaceId}/locations/add'); }),
        ListTile(leading: const Icon(Icons.delete, color: Colors.red),
          title: Text(l10n.deleteLocation, style: const TextStyle(color: Colors.red)),
          onTap: () async {
            Navigator.pop(ctx);
            final ok = await showConfirmDialog(context, title: l10n.deleteLocation,
                message: l10n.deleteLocationConfirm, confirmText: l10n.delete);
            if (ok == true && context.mounted) context.read<LocationBloc>().add(DeleteLocation(loc.id));
          }),
      ],
    )));
  }
}

class _LocationCard extends StatelessWidget {
  final Location location;
  final bool hasChildren;
  final int itemCount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const _LocationCard({required this.location, required this.hasChildren, required this.itemCount, required this.onTap, required this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = location.color != null ? Color(location.color!) : colors.primary;
    final hasPhoto = location.photoPath != null;
    return Card(
      clipBehavior: Clip.antiAlias, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.outlineVariant.withAlpha(80))),
      child: InkWell(onTap: onTap, onLongPress: onLongPress,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 132,
            child: hasPhoto
                ? Image.file(File(location.photoPath!), fit: BoxFit.cover)
                : Container(color: color.withAlpha(20),
                    child: Center(child: Icon(hasChildren ? Icons.folder : Icons.inventory_2,
                        size: 36, color: color.withAlpha(150))))),
          Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, children: [
            Text(location.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(children: [
              Text('$itemCount items', style: TextStyle(fontSize: 11, color: colors.outline)),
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
