import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../common/widgets/responsive_layout.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final path = GoRouterState.of(context).uri.path;
    final currentIndex = _tabIndexForPath(path);
    final isNestedRoute =
        path != '/spaces' &&
        path != '/suites' &&
        path != '/items' &&
        path != '/profile';

    final tabTitles = [
      l10n.tabHome,
      l10n.tabSuites,
      l10n.tabItems,
      l10n.tabProfile,
    ];
    final overlayStyle = AppTheme.overlayStyleFor(
      Theme.of(context).colorScheme,
    );
    final layoutSize = context.layoutSize;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: switch (layoutSize) {
        ScreenLayoutSize.compact => _buildCompactShell(
          context,
          l10n: l10n,
          currentIndex: currentIndex,
          isNestedRoute: isNestedRoute,
          tabTitles: tabTitles,
        ),
        ScreenLayoutSize.medium => _buildMediumShell(
          context,
          l10n: l10n,
          currentIndex: currentIndex,
          isNestedRoute: isNestedRoute,
          tabTitles: tabTitles,
        ),
        ScreenLayoutSize.expanded => _buildExpandedShell(
          context,
          l10n: l10n,
          currentIndex: currentIndex,
          isNestedRoute: isNestedRoute,
          tabTitles: tabTitles,
        ),
      },
    );
  }

  Widget _buildCompactShell(
    BuildContext context, {
    required AppLocalizations l10n,
    required int currentIndex,
    required bool isNestedRoute,
    required List<String> tabTitles,
  }) {
    return DesktopShellScope(
      hasSidebarNavigation: false,
      hasExpandedSidebar: false,
      child: Scaffold(
        appBar: isNestedRoute
            ? null
            : AppBar(
                title: Text(tabTitles[currentIndex]),
                actions: [
                  if (currentIndex != 3)
                    _IdentityAvatarButton(
                      key: const ValueKey('identity_switcher'),
                      onTap: () => context.push('/identities'),
                    ),
                ],
              ),
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) => context.go(_rootPathForTab(index)),
          destinations: [
            NavigationDestination(
              key: const ValueKey('home_tab'),
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.tabHome,
            ),
            NavigationDestination(
              key: const ValueKey('suites_tab'),
              icon: const Icon(Icons.widgets_outlined),
              selectedIcon: const Icon(Icons.widgets),
              label: l10n.tabSuites,
            ),
            NavigationDestination(
              key: const ValueKey('items_tab'),
              icon: const Icon(Icons.inventory_2_outlined),
              selectedIcon: const Icon(Icons.inventory_2),
              label: l10n.tabItems,
            ),
            NavigationDestination(
              key: const ValueKey('profile_tab'),
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l10n.tabProfile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediumShell(
    BuildContext context, {
    required AppLocalizations l10n,
    required int currentIndex,
    required bool isNestedRoute,
    required List<String> tabTitles,
  }) {
    final colors = Theme.of(context).colorScheme;
    return DesktopShellScope(
      hasSidebarNavigation: true,
      hasExpandedSidebar: false,
      child: Scaffold(
        body: Row(
          children: [
            NavigationRail(
              key: const ValueKey('desktop_navigation_rail'),
              backgroundColor: colors.surfaceContainerLow,
              selectedIndex: currentIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) =>
                  context.go(_rootPathForTab(index)),
              leading: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 12),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.inventory_2_rounded,
                        size: 22,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    IconButton.filledTonal(
                      key: const ValueKey('rail_add_item_button'),
                      tooltip: l10n.addItem,
                      onPressed: () => context.push('/items/add'),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _IdentityAvatarButton(
                      key: currentIndex == 3
                          ? null
                          : const ValueKey('identity_switcher'),
                      padding: EdgeInsets.zero,
                      onTap: () => context.push('/identities'),
                    ),
                  ),
                ),
              ),
              destinations: [
                NavigationRailDestination(
                  icon: const KeyedSubtree(
                    key: ValueKey('home_tab'),
                    child: Icon(Icons.home_outlined),
                  ),
                  selectedIcon: const KeyedSubtree(
                    key: ValueKey('home_tab'),
                    child: Icon(Icons.home),
                  ),
                  label: Text(l10n.tabHome),
                ),
                NavigationRailDestination(
                  icon: const KeyedSubtree(
                    key: ValueKey('suites_tab'),
                    child: Icon(Icons.widgets_outlined),
                  ),
                  selectedIcon: const KeyedSubtree(
                    key: ValueKey('suites_tab'),
                    child: Icon(Icons.widgets),
                  ),
                  label: Text(l10n.tabSuites),
                ),
                NavigationRailDestination(
                  icon: const KeyedSubtree(
                    key: ValueKey('items_tab'),
                    child: Icon(Icons.inventory_2_outlined),
                  ),
                  selectedIcon: const KeyedSubtree(
                    key: ValueKey('items_tab'),
                    child: Icon(Icons.inventory_2),
                  ),
                  label: Text(l10n.tabItems),
                ),
                NavigationRailDestination(
                  icon: const KeyedSubtree(
                    key: ValueKey('profile_tab'),
                    child: Icon(Icons.person_outline),
                  ),
                  selectedIcon: const KeyedSubtree(
                    key: ValueKey('profile_tab'),
                    child: Icon(Icons.person),
                  ),
                  label: Text(l10n.tabProfile),
                ),
              ],
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colors.outlineVariant.withAlpha(120),
            ),
            Expanded(
              child: _DesktopContentHost(
                title: isNestedRoute ? null : tabTitles[currentIndex],
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedShell(
    BuildContext context, {
    required AppLocalizations l10n,
    required int currentIndex,
    required bool isNestedRoute,
    required List<String> tabTitles,
  }) {
    final colors = Theme.of(context).colorScheme;
    final destinations = [
      (
        key: const ValueKey('home_tab'),
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: l10n.tabHome,
      ),
      (
        key: const ValueKey('suites_tab'),
        icon: Icons.widgets_outlined,
        selectedIcon: Icons.widgets,
        label: l10n.tabSuites,
      ),
      (
        key: const ValueKey('items_tab'),
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2,
        label: l10n.tabItems,
      ),
      (
        key: const ValueKey('profile_tab'),
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: l10n.tabProfile,
      ),
    ];

    return DesktopShellScope(
      hasSidebarNavigation: true,
      hasExpandedSidebar: true,
      child: Scaffold(
        body: Row(
          children: [
            Container(
              key: const ValueKey('desktop_expanded_sidebar'),
              width: 236,
              color: colors.surfaceContainerLow,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              Icons.inventory_2_rounded,
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.appTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                      child: FilledButton.icon(
                        key: const ValueKey('sidebar_add_item_button'),
                        onPressed: () => context.push('/items/add'),
                        icon: const Icon(Icons.add, size: 19),
                        label: Text(l10n.addItem),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: destinations.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final dest = destinations[index];
                          final selected = index == currentIndex;
                          return Material(
                            color: selected
                                ? colors.secondaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: dest.key,
                              onTap: () => context.go(_rootPathForTab(index)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected ? dest.selectedIcon : dest.icon,
                                      size: 21,
                                      color: selected
                                          ? colors.onSecondaryContainer
                                          : colors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        dest.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: selected
                                                  ? colors.onSecondaryContainer
                                                  : colors.onSurfaceVariant,
                                              fontWeight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withAlpha(120),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: _ExpandedIdentityTile(
                        key: currentIndex == 3
                            ? null
                            : const ValueKey('identity_switcher'),
                        onTap: () => context.push('/identities'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colors.outlineVariant.withAlpha(120),
            ),
            Expanded(
              child: _DesktopContentHost(
                title: isNestedRoute ? null : tabTitles[currentIndex],
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopContentHost extends StatelessWidget {
  const _DesktopContentHost({required this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (title == null) {
      return child;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
          child: CenteredContentContainer(
            maxWidth: 1160,
            child: Text(
              title!,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _IdentityAvatarButton extends StatelessWidget {
  const _IdentityAvatarButton({
    super.key,
    required this.onTap,
    this.padding = const EdgeInsets.only(right: 14),
  });

  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is! SettingsLoaded) {
          return const SizedBox.shrink();
        }
        final activeIdentity = state.settings.activeIdentity;
        final avatar = _avatarFor(state, activeIdentity);
        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: padding,
            child: _IdentityCircleAvatar(
              activeIdentity: activeIdentity,
              avatarPath: avatar,
              radius: 16,
            ),
          ),
        );
      },
    );
  }
}

class _ExpandedIdentityTile extends StatelessWidget {
  const _ExpandedIdentityTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is! SettingsLoaded) {
          return const SizedBox.shrink();
        }
        final activeIdentity = state.settings.activeIdentity ?? l10n.appTitle;
        final avatar = _avatarFor(state, state.settings.activeIdentity);
        return Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  _IdentityCircleAvatar(
                    activeIdentity: activeIdentity,
                    avatarPath: avatar,
                    radius: 16,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeIdentity,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        Text(
                          l10n.identities,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.unfold_more_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IdentityCircleAvatar extends StatelessWidget {
  const _IdentityCircleAvatar({
    required this.activeIdentity,
    required this.avatarPath,
    required this.radius,
  });

  final String? activeIdentity;
  final String? avatarPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final hasFile = avatarPath != null && File(avatarPath!).existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: hasFile ? null : _avatarColor(activeIdentity ?? 'O'),
      backgroundImage: hasFile ? FileImage(File(avatarPath!)) : null,
      child: hasFile
          ? null
          : Text(
              (activeIdentity ?? 'O').characters.first,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}

String? _avatarFor(SettingsLoaded state, String? activeIdentity) {
  final idx = state.settings.identities.indexOf(activeIdentity ?? '');
  if (idx >= 0 && idx < state.settings.identityAvatars.length) {
    return state.settings.identityAvatars[idx];
  }
  return null;
}

int _tabIndexForPath(String path) {
  if (path.startsWith('/suites')) return 1;
  if (path.startsWith('/items')) return 2;
  if (path.startsWith('/profile')) return 3;
  return 0;
}

String _rootPathForTab(int index) {
  return switch (index) {
    0 => '/spaces',
    1 => '/suites',
    2 => '/items',
    3 => '/profile',
    _ => '/spaces',
  };
}

Color _avatarColor(String name) {
  const colors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.pink,
    Colors.amber,
    Colors.indigo,
    Colors.brown,
    Colors.red,
    Colors.teal,
    Colors.deepPurple,
  ];
  return colors[name.hashCode.abs() % colors.length].shade400;
}
