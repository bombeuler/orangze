import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_event.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../data/models/suite.dart';
import '../../../data/models/item.dart';
import '../../../data/models/location.dart';
import '../../../data/models/tag.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../home/screens/widgets/item_card.dart';

class SuiteDetailScreen extends StatelessWidget {
  final String suiteId;
  const SuiteDetailScreen({super.key, required this.suiteId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SuiteBloc, SuiteState>(
      builder: (context, suiteState) {
        if (suiteState is! SuitesLoaded) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final suite = suiteState.suites.where((s) => s.id == suiteId).firstOrNull;
        if (suite == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('Suite not found')));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(suite.name),
            actions: [
              IconButton(icon: const Icon(Icons.edit),
                  onPressed: () => context.push('/profile/suites/$suiteId/edit')),
              IconButton(icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final ok = await showConfirmDialog(context, title: l10n.deleteSuite,
                        message: l10n.deleteSuiteConfirm, confirmText: l10n.delete);
                    if (ok == true && context.mounted) {
                      context.read<SuiteBloc>().add(DeleteSuite(suite.id));
                      if (context.canPop()) context.pop();
                    }
                  }),
            ],
          ),
          body: BlocBuilder<LocationBloc, LocationState>(
            builder: (context, locState) {
              final locs = locState is LocationsLoaded ? locState.locations : <Location>[];
              return BlocBuilder<ItemBloc, ItemState>(
                builder: (context, itemState) {
                  if (itemState is! ItemsLoaded) {
                    return const Center(child: CircularProgressIndicator());
                  }
                    final members = itemState.items
                        .where((i) => suite.memberItemIds.contains(i.id))
                        .toList();
                    final tagState = context.read<TagBloc>().state;
                    final allTags = tagState is TagsLoaded ? tagState.tags : <Tag>[];

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                          child: Row(
                            children: [
                              Text('${members.length} ${l10n.suiteMembers}',
                                  style: Theme.of(context).textTheme.titleSmall),
                              const Spacer(),
                              if (members.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () => _showMoveDialog(context, suite),
                                  icon: const Icon(Icons.move_to_inbox, size: 18),
                                  label: Text(l10n.moveSuite),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: members.isEmpty
                              ? Center(child: Text(l10n.noItems))
                              : GridView.builder(
                                  padding: const EdgeInsets.all(10),
                                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 200, childAspectRatio: 0.85,
                                    crossAxisSpacing: 10, mainAxisSpacing: 10,
                                  ),
                                  itemCount: members.length,
                                  itemBuilder: (_, i) {
                                    final item = members[i];
                                    final loc = locs.where((l) => l.id == item.locationId).firstOrNull;
                                    final locPath = loc != null ? _buildPath(locs, loc.id) : null;
                                    final tagNames_ = allTags
                                        .where((t) => item.tags.contains(t.id))
                                        .map((t) => t.name)
                                        .toList();
                                    return ItemCard(
                                      itemId: item.id, name: item.name,
                                      quantity: item.quantity, isFrequent: item.isFrequent,
                                      expiryDate: item.expiryDate,
                                      tagNames: tagNames_,
                                      locationPath: locPath,
                                      identityName: item.identity,
                                      onTap: () => context.push('/items/${item.id}'),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                },
              );
            },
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

  void _showMoveDialog(BuildContext context, Suite suite) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocBuilder<LocationBloc, LocationState>(
        builder: (context, locState) {
          if (locState is! LocationsLoaded) return const SizedBox.shrink();
          return ListView(
            shrinkWrap: true,
            children: locState.locations.map((loc) => ListTile(
              leading: const Icon(Icons.folder),
              title: Text(loc.name),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await showConfirmDialog(context, title: l10n.moveSuite,
                    message: l10n.moveSuiteConfirm, confirmText: l10n.move, confirmColor: Colors.blue);
                if (ok == true && context.mounted) {
                  context.read<SuiteBloc>().add(MoveSuiteMembers(suite.id, loc.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.moveSuiteSuccess)));
                }
              },
            )).toList(),
          );
        },
      ),
    );
  }
}
