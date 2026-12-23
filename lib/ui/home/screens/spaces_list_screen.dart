import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../bloc/space/space_bloc.dart';
import '../../../../bloc/space/space_event.dart';
import '../../../../bloc/space/space_state.dart';
import '../../../../bloc/item/item_bloc.dart';
import '../../../../bloc/item/item_event.dart';
import '../../../../bloc/item/item_state.dart';
import '../../../../bloc/location/location_bloc.dart';
import '../../../../bloc/location/location_event.dart';
import '../../../../bloc/location/location_state.dart';
import '../../../../bloc/settings/settings_bloc.dart';
import '../../../../bloc/settings/settings_state.dart';
import '../../../../data/models/space.dart';
import '../../../../data/models/location.dart';
import '../../../../data/models/item.dart';
import '../../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/confirm_dialog.dart';
import 'widgets/space_card.dart';

class SpacesListScreen extends StatelessWidget {
  const SpacesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final activeIdentity = settingsState is SettingsLoaded
            ? settingsState.settings.activeIdentity
            : null;

        return Scaffold(
          body: BlocListener<SpaceBloc, SpaceState>(
            listenWhen: (_, state) =>
                state is SpacesLoaded || state is SpaceError,
            listener: (context, state) {
              if (state is SpacesLoaded) {
                context.read<LocationBloc>().add(LoadLocations());
                context.read<ItemBloc>().add(LoadItems());
              } else if (state is SpaceError) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            child: BlocBuilder<SpaceBloc, SpaceState>(
              builder: (context, state) {
                if (state is SpaceLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is SpacesLoaded) {
                  if (state.spaces.isEmpty) {
                    return EmptyState(
                      icon: Icons.home_work_outlined,
                      message: l10n.noSpaces,
                      hint: l10n.noSpacesHint,
                    );
                  }

                  return BlocBuilder<ItemBloc, ItemState>(
                    builder: (context, itemState) {
                      var items = itemState is ItemsLoaded
                          ? itemState.items
                          : <Item>[];
                      if (activeIdentity != null) {
                        items = items
                            .where((i) => i.identity == activeIdentity)
                            .toList();
                      }

                      return BlocBuilder<LocationBloc, LocationState>(
                        builder: (context, locState) {
                          final locs = locState is LocationsLoaded
                              ? locState.locations
                              : <Location>[];

                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                            itemCount: state.spaces.length,
                            itemBuilder: (context, index) {
                              final space = state.spaces[index];
                              final spaceLocIds = locs
                                  .where((l) => l.spaceId == space.id)
                                  .map((l) => l.id)
                                  .toSet();
                              final count = items
                                  .where(
                                    (i) => spaceLocIds.contains(i.locationId),
                                  )
                                  .length;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: SpaceCard(
                                  space: space,
                                  itemCount: count,
                                  locationCount: spaceLocIds.length,
                                  onTap: () =>
                                      context.push('/spaces/${space.id}'),
                                  onMore: () => _showSpaceMenu(context, space),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                }

                if (state is SpaceError) {
                  return Center(child: Text(state.message));
                }

                return const SizedBox.shrink();
              },
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add_space',
            key: const ValueKey('add_space_fab'),
            onPressed: () => context.push('/spaces/add'),
            icon: const Icon(Icons.add),
            label: Text(l10n.addSpace),
          ),
        );
      },
    );
  }

  void _showSpaceMenu(BuildContext context, Space space) {
    final l10n = AppLocalizations.of(context);
    final settingsState = context.read<SettingsBloc>().state;
    final isDefault =
        settingsState is SettingsLoaded &&
        settingsState.settings.defaultSpaceId == space.id;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(l10n.editSpace),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/spaces/${space.id}/edit');
              },
            ),
            if (!isDefault)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  l10n.deleteSpace,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final confirmed = await showConfirmDialog(
                    context,
                    title: l10n.deleteSpace,
                    message: l10n.deleteSpaceConfirm,
                    confirmText: l10n.delete,
                  );
                  if (confirmed == true && context.mounted) {
                    context.read<SpaceBloc>().add(DeleteSpace(space.id));
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
