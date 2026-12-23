import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:saver_gallery/saver_gallery.dart';

import '../../../bloc/item/item_bloc.dart';
import '../../../bloc/item/item_event.dart';
import '../../../bloc/item/item_state.dart';
import '../../../bloc/location/location_bloc.dart';
import '../../../bloc/location/location_state.dart';
import '../../../bloc/suite/suite_bloc.dart';
import '../../../bloc/suite/suite_state.dart';
import '../../../bloc/tag/tag_bloc.dart';
import '../../../bloc/tag/tag_state.dart';
import '../../../bloc/category/category_bloc.dart';
import '../../../bloc/category/category_state.dart';
import '../../../../data/models/item_image.dart';
import '../../../../data/models/category.dart';
import '../../../../data/models/location.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../l10n/l10n.dart';
import '../../../../data/repositories/item_image_repository.dart';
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
          final item = state.items.where((i) => i.id == itemId).firstOrNull;

          if (item == null) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(child: Text(l10n.itemNotFound)),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(item.name),
              actions: [
                IconButton(
                  tooltip: l10n.editItem,
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.push('/items/$itemId/edit'),
                ),
                IconButton(
                  tooltip: l10n.deleteItem,
                  icon: const Icon(Icons.more_vert),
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
                  _ItemPhotoGallery(itemId: item.id),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '×${item.quantity}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  if (item.isFrequent) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: Theme.of(context).colorScheme.tertiary,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.isFrequent,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    l10n.locationPath,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: _LocationPathBuilder(locationId: item.locationId),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.itemDetail,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Identity
                          if (item.identity != null) ...[
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item.identity!,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],

                          // Category
                          if (item.categoryId != null)
                            BlocBuilder<CategoryBloc, CategoryState>(
                              builder: (context, catState) {
                                if (catState is CategoriesLoaded) {
                                  final path = _buildCatPath(
                                    catState.categories,
                                    item.categoryId!,
                                  );
                                  return Column(
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.category_outlined,
                                            size: 18,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            path,
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.outline,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),

                          // Tags
                          BlocBuilder<TagBloc, TagState>(
                            builder: (context, tagState) {
                              if (tagState is TagsLoaded &&
                                  item.tags.isNotEmpty) {
                                final itemTags = tagState.tags
                                    .where((t) => item.tags.contains(t.id))
                                    .toList();
                                if (itemTags.isNotEmpty) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.tags,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        children: itemTags
                                            .map(
                                              (t) => SimpleTagChip(
                                                label: t.name,
                                                color: Color(t.color),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 14),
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
                  ),

                  // Note
                  if (item.note != null && item.note!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.note,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(item.note!),
                      ),
                    ),
                  ],

                  // Expiry date
                  if (item.expiryDate != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.expiryDate,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              item.expiryDate!.isBefore(DateTime.now())
                                  ? Icons.warning_amber
                                  : Icons.event,
                              size: 18,
                              color: item.expiryDate!.isBefore(DateTime.now())
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.tertiary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              item.expiryDate!.toDisplayDate(
                                Localizations.localeOf(context).languageCode,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                              const SizedBox(height: 24),
                              Text(
                                l10n.belongsToSuites,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              Card(
                                child: Column(
                                  children: suites
                                      .map(
                                        (s) => ListTile(
                                          leading: const Icon(
                                            Icons.widgets_outlined,
                                          ),
                                          title: Text(s.name),
                                          trailing: const Icon(
                                            Icons.chevron_right,
                                          ),
                                          onTap: () => context.push(
                                            '/profile/suites/${s.id}',
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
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

  String _buildCatPath(List<Category> cats, String id) {
    final parts = <String>[];
    String? cur = id;
    while (cur != null) {
      final c = cats.where((cc) => cc.id == cur).firstOrNull;
      if (c == null) break;
      parts.insert(0, c.name);
      cur = c.parentId;
    }
    return parts.join(' > ');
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
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  String _buildPath(List<Location> locations, String locId) =>
      locations.where((location) => location.id == locId).firstOrNull?.name ??
      '';
}

class _ItemPhotoGallery extends StatelessWidget {
  final String itemId;

  const _ItemPhotoGallery({required this.itemId});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ItemImageRepository>();
    final images = repo.getByItemId(itemId);

    if (images.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Icon(
            Icons.inventory_2_outlined,
            size: 52,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    return SizedBox(
      height: 240,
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
              onLongPress: () => _showPhotoActions(context, img.filePath),
              child: Hero(
                tag: img.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(img.filePath),
                    width: 260,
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
    BuildContext context,
    List<ItemImage> images,
    int initialIndex,
  ) {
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
                  child: GestureDetector(
                    onLongPress: () =>
                        _showPhotoActions(context, images[i].filePath),
                    child: Center(child: Image.file(File(images[i].filePath))),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _saveToGallery(BuildContext context, String imagePath) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = await SaverGallery.saveFile(
        filePath: imagePath,
        fileName: p.basename(imagePath),
        albumPath: 'Orangze',
        skipIfExists: false,
      );
      if (!context.mounted) return;
      final message = result.isSuccess
          ? l10n.photoSavedToGallery
          : l10n.photoSaveToGalleryFailed(
              result.errorMessage ?? 'Unknown error',
            );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.photoSaveToGalleryFailed('$error'))),
      );
    }
  }

  Future<void> _showPhotoActions(BuildContext context, String imagePath) async {
    final l10n = AppLocalizations.of(context);
    final shouldSave = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.download),
          title: Text(l10n.savePhotoToGallery),
          onTap: () => Navigator.pop(sheetContext, true),
        ),
      ),
    );
    if (shouldSave == true && context.mounted) {
      await _saveToGallery(context, imagePath);
    }
  }
}
