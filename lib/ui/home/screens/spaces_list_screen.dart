import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../bloc/category/category_bloc.dart';
import '../../../../bloc/category/category_state.dart';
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
import '../../../../bloc/suite/suite_bloc.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/models/category.dart';
import '../../../../data/models/space.dart';
import '../../../../data/models/location.dart';
import '../../../../data/models/item.dart';
import '../../../../data/repositories/daily_suite_plan_repository.dart';
import '../../../../data/repositories/item_image_repository.dart';
import '../../../../l10n/l10n.dart';
import '../../common/widgets/empty_state.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/item_thumbnail.dart';
import '../../common/widgets/adaptive_sheet.dart';
import '../../common/widgets/responsive_layout.dart';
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

                if (state is SpaceError) {
                  return Center(child: Text(state.message));
                }

                if (state is! SpacesLoaded) {
                  return const SizedBox.shrink();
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
                        final locationsById = {
                          for (final loc in locs) loc.id: loc,
                        };
                        final categoryState = context
                            .watch<CategoryBloc>()
                            .state;
                        final categoriesById = categoryState is CategoriesLoaded
                            ? {
                                for (final category in categoryState.categories)
                                  category.id: category,
                              }
                            : const <String, Category>{};
                        context.watch<SuiteBloc>();

                        final todayBag = activeIdentity == null
                            ? null
                            : context
                                  .read<DailySuitePlanRepository>()
                                  .getByDate(activeIdentity, DateTime.now());
                        final todayBagItemIds =
                            todayBag?.itemIds ?? const <String>[];
                        final itemIds = items.map((item) => item.id).toSet();
                        final todayBagCount = todayBagItemIds
                            .where(itemIds.contains)
                            .length;
                        final todayBagPackedCount =
                            (todayBag?.checkedItemIds ?? const <String>[])
                                .where(
                                  (id) =>
                                      itemIds.contains(id) &&
                                      todayBagItemIds.contains(id),
                                )
                                .length;
                        final expiredCount = items
                            .where(
                              (item) =>
                                  item.expiryDate != null &&
                                  item.expiryDate!.isExpired,
                            )
                            .length;
                        final expiringSoonCount = items
                            .where(
                              (item) =>
                                  item.expiryDate != null &&
                                  item.expiryDate!.isExpiringSoon,
                            )
                            .length;
                        final frequentItems =
                            items.where((item) => item.isFrequent).toList()
                              ..sort(
                                (a, b) => b.updatedAt.compareTo(a.updatedAt),
                              );
                        final primaryImages = frequentItems.isEmpty
                            ? const <String, String>{}
                            : {
                                for (final entry
                                    in context
                                        .read<ItemImageRepository>()
                                        .primaryByItemId()
                                        .entries)
                                  entry.key: entry.value.filePath,
                              };

                        final hasFocusRow =
                            todayBagCount > 0 ||
                            expiredCount > 0 ||
                            expiringSoonCount > 0;

                        final isWide = context.isWideLayout;
                        final padding = isWide
                            ? const EdgeInsets.fromLTRB(24, 10, 24, 40)
                            : const EdgeInsets.fromLTRB(16, 6, 16, 96);

                        return SingleChildScrollView(
                          padding: padding,
                          child: CenteredContentContainer(
                            maxWidth: 1160,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _HomeSearchBar(
                                  hint: l10n.searchItemsHint,
                                  onTap: () =>
                                      context.go('/items?focusSearch=1'),
                                ),
                                if (hasFocusRow) ...[
                                  const SizedBox(height: 14),
                                  _TodayFocusRow(
                                    todayBagCount: todayBagCount,
                                    todayBagPackedCount: todayBagPackedCount,
                                    expiredCount: expiredCount,
                                    expiringSoonCount: expiringSoonCount,
                                    onTapTodayBag: () => context.go('/suites'),
                                    onTapExpiry: () => context.go(
                                      '/items?filter=${expiredCount > 0 ? 'expired' : 'expiringSoon'}',
                                    ),
                                  ),
                                ],
                                if (frequentItems.isNotEmpty) ...[
                                  const SizedBox(height: 18),
                                  Row(
                                    children: [
                                      Text(
                                        l10n.frequentItems,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const Spacer(),
                                      TextButton(
                                        onPressed: () => context.go(
                                          '/items?filter=frequent',
                                        ),
                                        child: Text(l10n.viewAll),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  if (isWide)
                                    GridView.builder(
                                      key: const ValueKey(
                                        'home_frequent_items_grid',
                                      ),
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithMaxCrossAxisExtent(
                                            maxCrossAxisExtent: 280,
                                            mainAxisExtent: 82,
                                            mainAxisSpacing: 10,
                                            crossAxisSpacing: 10,
                                          ),
                                      itemCount: frequentItems.length > 8
                                          ? 8
                                          : frequentItems.length,
                                      itemBuilder: (_, index) {
                                        final item = frequentItems[index];
                                        return _FrequentItemCard(
                                          item: item,
                                          imagePath: primaryImages[item.id],
                                          locationName:
                                              locationsById[item.locationId]
                                                  ?.name,
                                          categoryName:
                                              categoriesById[item.categoryId]
                                                  ?.name,
                                          width: null,
                                          onTap: () =>
                                              context.push('/items/${item.id}'),
                                        );
                                      },
                                    )
                                  else
                                    SizedBox(
                                      height: 78,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: frequentItems.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: 10),
                                        itemBuilder: (_, index) {
                                          final item = frequentItems[index];
                                          final locationName =
                                              locationsById[item.locationId]
                                                  ?.name;
                                          final categoryName =
                                              categoriesById[item.categoryId]
                                                  ?.name;
                                          return _FrequentItemCard(
                                            item: item,
                                            imagePath: primaryImages[item.id],
                                            locationName: locationName,
                                            categoryName: categoryName,
                                            onTap: () => context.push(
                                              '/items/${item.id}',
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Text(
                                      l10n.mySpaces,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const Spacer(),
                                    TextButton.icon(
                                      key: const ValueKey('add_space_fab'),
                                      onPressed: () =>
                                          context.push('/spaces/add'),
                                      icon: const Icon(Icons.add, size: 18),
                                      label: Text(l10n.addSpace),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                if (state.spaces.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 32),
                                    child: EmptyState(
                                      icon: Icons.home_work_outlined,
                                      message: l10n.noSpaces,
                                      hint: l10n.noSpacesHint,
                                    ),
                                  )
                                else if (isWide)
                                  GridView.builder(
                                    key: const ValueKey('home_spaces_grid'),
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                          maxCrossAxisExtent: 380,
                                          mainAxisExtent: 108,
                                          mainAxisSpacing: 12,
                                          crossAxisSpacing: 12,
                                        ),
                                    itemCount: state.spaces.length,
                                    itemBuilder: (_, index) {
                                      final space = state.spaces[index];
                                      final spaceLocIds = locs
                                          .where((l) => l.spaceId == space.id)
                                          .map((l) => l.id)
                                          .toSet();
                                      final count = items
                                          .where(
                                            (i) => spaceLocIds.contains(
                                              i.locationId,
                                            ),
                                          )
                                          .length;
                                      return SpaceCard(
                                        space: space,
                                        itemCount: count,
                                        locationCount: spaceLocIds.length,
                                        onTap: () =>
                                            context.push('/spaces/${space.id}'),
                                        onMore: () =>
                                            _showSpaceMenu(context, space),
                                      );
                                    },
                                  )
                                else
                                  ...state.spaces.map((space) {
                                    final spaceLocIds = locs
                                        .where((l) => l.spaceId == space.id)
                                        .map((l) => l.id)
                                        .toSet();
                                    final count = items
                                        .where(
                                          (i) => spaceLocIds.contains(
                                            i.locationId,
                                          ),
                                        )
                                        .length;
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: SpaceCard(
                                        space: space,
                                        itemCount: count,
                                        locationCount: spaceLocIds.length,
                                        onTap: () =>
                                            context.push('/spaces/${space.id}'),
                                        onMore: () =>
                                            _showSpaceMenu(context, space),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          floatingActionButton: DesktopShellScope.hasSidebarNavigationOf(context)
              ? null
              : FloatingActionButton.extended(
                  heroTag: 'home_add_item',
                  key: const ValueKey('home_add_item_fab'),
                  onPressed: () => context.push('/items/add'),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addItem),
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

    showAdaptiveSheet(
      context: context,
      title: space.name,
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

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('home_search_bar'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(Icons.search, color: colors.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayFocusRow extends StatelessWidget {
  const _TodayFocusRow({
    required this.todayBagCount,
    required this.todayBagPackedCount,
    required this.expiredCount,
    required this.expiringSoonCount,
    required this.onTapTodayBag,
    required this.onTapExpiry,
  });

  final int todayBagCount;
  final int todayBagPackedCount;
  final int expiredCount;
  final int expiringSoonCount;
  final VoidCallback onTapTodayBag;
  final VoidCallback onTapExpiry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final hasExpiry = expiredCount > 0 || expiringSoonCount > 0;
    final expiryText = expiredCount > 0 && expiringSoonCount > 0
        ? l10n.expiredAndExpiring(expiredCount, expiringSoonCount)
        : expiredCount > 0
        ? l10n.expiredCount(expiredCount)
        : l10n.expiringCount(expiringSoonCount);

    final cards = <Widget>[
      if (todayBagCount > 0)
        Expanded(
          child: _FocusMetricCard(
            key: const ValueKey('home_today_bag_card'),
            icon: Icons.work_outline_rounded,
            title: l10n.todayBag,
            subtitle: todayBagPackedCount > 0
                ? l10n.packedProgress(todayBagPackedCount, todayBagCount)
                : l10n.itemsCount(todayBagCount),
            containerColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            onTap: onTapTodayBag,
          ),
        ),
      if (hasExpiry)
        Expanded(
          child: _FocusMetricCard(
            key: const ValueKey('home_expiry_alert_card'),
            icon: expiredCount > 0 ? Icons.error_outline : Icons.schedule,
            title: l10n.expiryAlert,
            subtitle: expiryText,
            containerColor: expiredCount > 0
                ? colors.errorContainer
                : colors.tertiaryContainer,
            foregroundColor: expiredCount > 0
                ? colors.onErrorContainer
                : colors.onTertiaryContainer,
            onTap: onTapExpiry,
          ),
        ),
    ];

    if (cards.length == 2) {
      return Row(children: [cards[0], const SizedBox(width: 10), cards[1]]);
    }
    return Row(children: cards);
  }
}

class _FocusMetricCard extends StatelessWidget {
  const _FocusMetricCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.containerColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color containerColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: containerColor,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: foregroundColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: foregroundColor.withAlpha(200),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: foregroundColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: foregroundColor.withAlpha(180),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FrequentItemCard extends StatelessWidget {
  const _FrequentItemCard({
    required this.item,
    required this.imagePath,
    required this.locationName,
    required this.categoryName,
    required this.onTap,
    this.width = 210,
  });

  final Item item;
  final String? imagePath;
  final String? locationName;
  final String? categoryName;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ItemThumbnail(
                imagePath: imagePath,
                size: 52,
                label: item.name,
                colorSeed: categoryName ?? item.name,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (locationName != null && locationName!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        locationName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (width == null) return card;
    return SizedBox(width: width, child: card);
  }
}
