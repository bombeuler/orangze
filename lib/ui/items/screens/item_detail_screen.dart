import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/space/space_bloc.dart';
import '../../../bloc/space/space_state.dart';
import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../../data/models/item.dart';
import '../../../../data/models/item_image.dart';
import '../../../../data/models/location.dart';
import '../../../../data/models/suite.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../l10n/l10n.dart';
import '../../../../data/repositories/item_image_repository.dart';
import '../../common/widgets/photo_grid.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/tag_chip.dart';

class ItemDetailScreen extends StatelessWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ItemBloc, ItemState>(
      builder: (context, state) {
        if (state is ItemsLoaded) {
          final item = state.items
              .where((i) => i.id == itemId)
              .firstOrNull;

          if (item == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Item not found')),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.itemDetail),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.push('/items/$itemId/edit'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: l10n.deleteItem,
                      message: l10n.deleteItemConfirm,
                      confirmText: l10n.delete,
                    );
                    if (confirmed == true && context.mounted) {
                      context.read<ItemBloc>().add(DeleteItem(item.id));
                      if (context.canPop()) context.pop();
                    }
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and quantity
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (item.quantity > 1)
                        Text(
                          '×${item.quantity}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                    ],
                  ),

                  // Photos
                  _ItemPhotoGallery(itemId: item.id),
                  const SizedBox(height: 12),

                  // Frequent indicator
                  if (item.isFrequent) ...[
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18),
                        SizedBox(width: 4),
                        Text('Frequently Used'),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Identity
                  if (item.identity != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 18, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(item.identity!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.outline)),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Location path
                  _LocationPathBuilder(locationId: item.locationId),
                  const SizedBox(height: 16),

                  // Tags
                  BlocBuilder<TagBloc, TagState>(
                    builder: (context, tagState) {
                      if (tagState is TagsLoaded && item.tags.isNotEmpty) {
                        final itemTags = tagState.tags
                            .where((t) => item.tags.contains(t.id))
                            .toList();
                        if (itemTags.isNotEmpty) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.tags,
                                  style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 4),
                              Wrap(
                                children: itemTags
                                    .map((t) => SimpleTagChip(
                                          label: t.name,
                                          color: Color(t.color),
                                        ))
                                    .toList(),
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // Note
                  if (item.note != null && item.note!.isNotEmpty) ...[
                    Text(l10n.note,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(item.note!),
                    const SizedBox(height: 16),
                  ],

                  // Expiry date
                  if (item.expiryDate != null) ...[
                    Text(l10n.expiryDate,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          item.expiryDate!.isBefore(DateTime.now())
                              ? Icons.warning_amber
                              : Icons.event,
                          size: 18,
                          color: item.expiryDate!.isBefore(DateTime.now())
                              ? Colors.red
                              : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Text(item.expiryDate!.toDisplayDate(
                            Localizations.localeOf(context).languageCode)),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Suites
                  BlocBuilder<SuiteBloc, SuiteState>(
                    builder: (context, suiteState) {
                      if (suiteState is SuitesLoaded) {
                        final suites = suiteState.suites
                            .where((s) => s.memberItemIds.contains(item.id))
                            .toList();

                        if (suites.isNotEmpty) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.belongsToSuites,
                                  style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 4),
                              ...suites.map((s) => ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.widgets),
                                    title: Text(s.name),
                                    onTap: () =>
                                        context.push('/profile/suites/${s.id}'),
                                  )),
                              const SizedBox(height: 16),
                            ],
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

class _LocationPathBuilder extends StatelessWidget {
  final String locationId;

  const _LocationPathBuilder({required this.locationId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, locState) {
        if (locState is LocationsLoaded) {
          final path = _buildPath(locState.locations, locationId);
          return Row(
            children: [
              const Icon(Icons.location_on, size: 18, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  path,
                  style: TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  String _buildPath(List<Location> locations, String locId) {
    final parts = <String>[];
    String? current = locId;

    while (current != null) {
      final cur = current!;
      final loc = locations.where((l) => l.id == cur).firstOrNull;
      if (loc == null) break;
      parts.insert(0, loc.name);
      current = loc.parentId;
    }

    return parts.join(' > ');
  }
}

class _ItemPhotoGallery extends StatelessWidget {
  final String itemId;

  const _ItemPhotoGallery({required this.itemId});

  @override
  Widget build(BuildContext context) {
    final repo = ItemImageRepository();
    final images = repo.getByItemId(itemId);

    if (images.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemBuilder: (context, index) {
          final img = images[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => _showFullScreen(context, images, index),
              child: Hero(
                tag: img.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(img.filePath),
                    width: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFullScreen(
      BuildContext context, List<ItemImage> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: images.length,
            itemBuilder: (_, i) {
              return Hero(
                tag: images[i].id,
                child: InteractiveViewer(
                  child: Center(
                    child: Image.file(File(images[i].filePath)),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
