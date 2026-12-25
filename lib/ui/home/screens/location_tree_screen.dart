import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_event.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../data/models/location.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';

class LocationTreeScreen extends StatefulWidget {
  const LocationTreeScreen({super.key, required this.spaceId});

  final String spaceId;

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
    return BlocListener<LocationBloc, LocationState>(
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
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.locations)),
        body: CenteredContentContainer(
          maxWidth: 960,
          child: BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locationState) {
            if (locationState is! LocationsLoaded) {
              return const Center(child: CircularProgressIndicator());
            }
            final locations =
                locationState.locations
                    .where((location) => location.spaceId == widget.spaceId)
                    .toList()
                  ..sort(
                    (left, right) => compareNames(
                      leftName: left.name,
                      leftId: left.id,
                      rightName: right.name,
                      rightId: right.id,
                    ),
                  );
            if (locations.isEmpty) {
              return EmptyState(
                icon: Icons.place_outlined,
                message: l10n.noLocations,
              );
            }
            return BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, settingsState) =>
                  BlocBuilder<ItemBloc, ItemState>(
                    builder: (context, itemState) {
                      final identity = settingsState is SettingsLoaded
                          ? settingsState.settings.activeIdentity
                          : null;
                      final items = itemState is ItemsLoaded
                          ? itemState.items
                                .where(
                                  (item) =>
                                      identity == null ||
                                      item.identity == identity,
                                )
                                .toList()
                          : const [];
                      return GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 190,
                              childAspectRatio: .64,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                        itemCount: locations.length,
                        itemBuilder: (_, index) {
                          final location = locations[index];
                          final count = items
                              .where((item) => item.locationId == location.id)
                              .length;
                          return _LocationCard(
                            location: location,
                            itemCount: count,
                            onTap: () => context.push(
                              '/spaces/${widget.spaceId}/${location.id}/edit',
                            ),
                            onLongPress: () => _showMenu(location),
                          );
                        },
                      );
                    },
                  ),
            );
          },
        ),
        ),
        floatingActionButton: FloatingActionButton(
          key: const ValueKey('add_location_fab'),
          onPressed: () =>
              context.push('/spaces/${widget.spaceId}/locations/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showMenu(Location location) {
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
                context.push('/spaces/${widget.spaceId}/${location.id}/edit');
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
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.location,
    required this.itemCount,
    required this.onTap,
    required this.onLongPress,
  });

  final Location location;
  final int itemCount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final color = location.color == null
        ? Theme.of(context).colorScheme.primary
        : Color(location.color!);
    final file = location.photoPath == null ? null : File(location.photoPath!);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: file == null
                  ? ColoredBox(
                      color: color.withAlpha(24),
                      child: Icon(Icons.place_outlined, size: 40, color: color),
                    )
                  : Image.file(
                      file,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: color.withAlpha(24),
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 40,
                          color: color,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                location.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Text(
                '$itemCount items',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
