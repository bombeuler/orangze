import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';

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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        appBar: isNestedRoute
            ? null
            : AppBar(
                title: Text(tabTitles[currentIndex]),
                actions: [
                  if (currentIndex != 3)
                    BlocBuilder<SettingsBloc, SettingsState>(
                      builder: (context, state) {
                        if (state is! SettingsLoaded) {
                          return const SizedBox.shrink();
                        }

                        final activeIdentity = state.settings.activeIdentity;
                        final idx = state.settings.identities.indexOf(
                          activeIdentity ?? '',
                        );
                        final avatar =
                            idx >= 0 &&
                                idx < state.settings.identityAvatars.length
                            ? state.settings.identityAvatars[idx]
                            : null;

                        return GestureDetector(
                          key: const ValueKey('identity_switcher'),
                          onTap: () => context.push('/identities'),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: avatar != null
                                  ? null
                                  : _avatarColor(activeIdentity ?? 'O'),
                              backgroundImage: avatar != null
                                  ? FileImage(File(avatar))
                                  : null,
                              child: avatar != null
                                  ? null
                                  : Text(
                                      (activeIdentity ?? 'O').characters.first,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            context.go(_rootPathForTab(index));
          },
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
