import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../core/utils/sort_utils.dart';
import '../../../data/models/suite.dart';
import '../../../data/models/location.dart';
import '../../../data/models/space.dart';
import '../../../data/repositories/item_image_repository.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';
import '../../home/screens/widgets/item_card.dart';

class SuiteDetailScreen extends StatelessWidget {
  final String suiteId;
  const SuiteDetailScreen({super.key, required this.suiteId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SuiteBloc, SuiteState>(
      listenWhen: (_, state) =>
          state is SuiteMembersMoved || state is SuiteError,
      listener: (context, state) {
        if (state is SuiteMembersMoved) {
          context.read<ItemBloc>().add(LoadItems());
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.moveSuiteSuccess)));
        } else if (state is SuiteError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      buildWhen: (_, state) =>
          state is SuitesLoaded ||
          state is SuiteLoading ||
          state is SuiteInitial,
      builder: (context, suiteState) {
        if (suiteState is! SuitesLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final suite = suiteState.suites
            .where((s) => s.id == suiteId)
            .firstOrNull;
        if (suite == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.suiteNotFound)),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(suite.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/suites/$suiteId/edit'),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: l10n.deleteSuite,
                    message: l10n.deleteSuiteConfirm,
                    confirmText: l10n.delete,
                  );
                  if (ok == true && context.mounted) {
                    context.read<SuiteBloc>().add(DeleteSuite(suite.id));
                    if (context.canPop()) context.pop();
                  }
                },
              ),
            ],
          ),
          body: CenteredContentContainer(
            maxWidth: 960,
            child: BlocBuilder<SpaceBloc, SpaceState>(
            builder: (context, spaceState) {
              final spaces = spaceState is SpacesLoaded
                  ? spaceState.spaces
                  : <Space>[];
              final spacesById = {for (final space in spaces) space.id: space};
              return BlocBuilder<LocationBloc, LocationState>(
                builder: (context, locState) {
                  final locs = locState is LocationsLoaded
                      ? locState.locations
                      : <Location>[];
                  final locationsById = {for (final loc in locs) loc.id: loc};
                  return BlocBuilder<ItemBloc, ItemState>(
                    builder: (context, itemState) {
                      if (itemState is! ItemsLoaded) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final members = itemState.items
                          .where((i) => suite.memberItemIds.contains(i.id))
                          .toList();
                      final imagesByItem = context
                          .read<ItemImageRepository>()
                          .groupByItemId();
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                            child: Row(
                              children: [
                                Text(
                                  '${members.length} ${l10n.suiteMembers}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const Spacer(),
                                if (members.isNotEmpty)
                                  TextButton.icon(
                                    onPressed: () =>
                                        _showMoveDialog(context, suite),
                                    icon: const Icon(
                                      Icons.move_to_inbox,
                                      size: 18,
                                    ),
                                    label: Text(l10n.moveSuite),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: members.isEmpty
                                ? Center(child: Text(l10n.noItems))
                                : ListView.separated(
                                    padding: const EdgeInsets.all(10),
                                    itemCount: members.length,
                                    itemBuilder: (_, i) {
                                      final item = members[i];
                                      final loc =
                                          locationsById[item.locationId];
                                      final locPath = loc != null
                                          ? _locationPath(loc, spacesById)
                                          : null;
                                      return ItemCard(
                                        itemId: item.id,
                                        name: item.name,
                                        quantity: item.quantity,
                                        isFrequent: item.isFrequent,
                                        expiryDate: item.expiryDate,
                                        locationPath: locPath,
                                        images:
                                            imagesByItem[item.id] ?? const [],
                                        onTap: () =>
                                            context.push('/items/${item.id}'),
                                      );
                                    },
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 8),
                                  ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
          ),
        );
      },
    );
  }

  String _locationPath(Location loc, Map<String, Space> spacesById) {
    final space = spacesById[loc.spaceId];
    return space == null ? loc.name : '${space.name} > ${loc.name}';
  }

  void _showMoveDialog(BuildContext context, Suite suite) {
    final l10n = AppLocalizations.of(context);
    final suiteBloc = context.read<SuiteBloc>();
    showAdaptiveSheet(
      context: context,
      title: l10n.moveSuite,
      showDragHandle: true,
      builder: (ctx) => BlocBuilder<SpaceBloc, SpaceState>(
        builder: (context, spaceState) {
          final spacesById = spaceState is SpacesLoaded
              ? {for (final space in spaceState.spaces) space.id: space}
              : const <String, Space>{};
          return BlocBuilder<LocationBloc, LocationState>(
            builder: (context, locState) {
              if (locState is! LocationsLoaded) return const SizedBox.shrink();
              final sortedLocations = List<Location>.from(locState.locations)
                ..sort(
                  (left, right) => compareNames(
                    leftName: _locationPath(left, spacesById),
                    leftId: left.id,
                    rightName: _locationPath(right, spacesById),
                    rightId: right.id,
                  ),
                );
              return ListView(
                shrinkWrap: true,
                children: sortedLocations
                    .map(
                      (loc) => ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text(_locationPath(loc, spacesById)),
                        onTap: () async {
                          Navigator.pop(ctx);
                          final ok = await showConfirmDialog(
                            context,
                            title: l10n.moveSuite,
                            message: l10n.moveSuiteConfirm,
                            confirmText: l10n.move,
                            confirmColor: Colors.blue,
                          );
                          if (ok == true) {
                            suiteBloc.add(MoveSuiteMembers(suite.id, loc.id));
                          }
                        },
                      ),
                    )
                    .toList(),
              );
            },
          );
        },
      ),
    );
  }
}
