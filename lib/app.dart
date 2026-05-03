import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/space_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/item_repository.dart';
import 'data/repositories/tag_repository.dart';
import 'data/repositories/suite_repository.dart';
import 'data/repositories/reminder_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/search_service.dart';
import 'data/services/image_service.dart';
import 'data/services/backup_service.dart';
import 'bloc/settings/settings_bloc.dart';
import 'bloc/settings/settings_event.dart';
import 'bloc/settings/settings_state.dart';
import 'bloc/space/space_bloc.dart';
import 'bloc/space/space_event.dart';
import 'bloc/location/location_bloc.dart';
import 'bloc/location/location_event.dart';
import 'bloc/item/item_bloc.dart';
import 'bloc/item/item_event.dart';
import 'bloc/tag/tag_bloc.dart';
import 'bloc/tag/tag_event.dart';
import 'bloc/suite/suite_bloc.dart';
import 'bloc/suite/suite_event.dart';
import 'bloc/reminder/reminder_bloc.dart';
import 'bloc/reminder/reminder_event.dart';
import 'bloc/quick_record/quick_record_bloc.dart';
import 'bloc/quick_record/quick_record_state.dart';
import 'l10n/l10n.dart';
import 'ui/shell/main_shell.dart';
import 'ui/home/screens/spaces_list_screen.dart';
import 'ui/home/screens/location_tree_screen.dart';
import 'ui/home/screens/location_detail_screen.dart';
import 'ui/home/screens/add_edit_space_screen.dart';
import 'ui/home/screens/add_edit_location_screen.dart';
import 'ui/items/screens/items_list_screen.dart';
import 'ui/items/screens/item_detail_screen.dart';
import 'ui/items/screens/add_edit_item_screen.dart';
import 'ui/profile/screens/profile_screen.dart';
import 'ui/profile/screens/tags_list_screen.dart';
import 'ui/profile/screens/suites_list_screen.dart';
import 'ui/profile/screens/suite_detail_screen.dart';
import 'ui/profile/screens/add_edit_suite_screen.dart';
import 'ui/profile/screens/reminders_screen.dart';
import 'ui/profile/screens/backup_screen.dart';
import 'ui/profile/screens/identities_screen.dart';
import 'ui/profile/screens/settings_screen.dart';

class OrangzeApp extends StatelessWidget {
  const OrangzeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsRepo = SettingsRepository();
    final searchService = SearchService();
    final imageService = ImageService();
    final backupService = BackupService();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
    final tagRepo = TagRepository();
    final suiteRepo = SuiteRepository();
    final reminderRepo = ReminderRepository();

    final router = _buildRouter();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: backupService),
        RepositoryProvider.value(value: searchService),
        RepositoryProvider.value(value: imageService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsBloc(settingsRepo, spaceRepo)..add(LoadSettings())),
          BlocProvider(create: (_) => SpaceBloc(spaceRepo, locationRepo, itemRepo, settingsRepo)..add(LoadSpaces())),
          BlocProvider(create: (_) => LocationBloc(locationRepo, itemRepo, settingsRepo)..add(LoadLocations())),
          BlocProvider(create: (_) => ItemBloc(itemRepo, locationRepo, suiteRepo)..add(LoadItems())),
          BlocProvider(create: (_) => TagBloc(tagRepo)..add(LoadTags())),
          BlocProvider(create: (_) => SuiteBloc(suiteRepo, itemRepo)..add(LoadSuites())),
          BlocProvider(create: (_) => ReminderBloc(reminderRepo)..add(LoadReminders())),
          BlocProvider(create: (_) => QuickRecordBloc(QuickRecordState.initial())),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            ThemeMode themeMode = ThemeMode.system;
            Locale locale = const Locale('zh');
            int themeColorIndex = 0;

            if (state is SettingsLoaded) {
              themeMode = ThemeMode.values.elementAt(state.settings.themeMode.clamp(0, 2));
              themeColorIndex = state.settings.themeColorIndex.clamp(0, AppTheme.palettes.length - 1);
              if (state.settings.locale != null) {
                locale = Locale(state.settings.locale!);
              }
            }

            final seed = AppTheme.seedColor(themeColorIndex);

            return MaterialApp.router(
              title: 'Orangze',
              theme: AppTheme.light(seedColor: seed),
              darkTheme: AppTheme.dark(seedColor: seed),
              themeMode: themeMode,
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('en'),
                Locale('zh'),
              ],
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/spaces',
      routes: [
        GoRoute(
          path: '/identities',
          builder: (_, __) => const IdentitiesScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/spaces',
                builder: (_, __) => const SpacesListScreen(),
                routes: [
                  GoRoute(path: 'add', builder: (_, __) => const AddEditSpaceScreen()),
                  GoRoute(
                    path: ':spaceId',
                    builder: (_, state) => LocationTreeScreen(
                      spaceId: state.pathParameters['spaceId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => AddEditSpaceScreen(
                          spaceId: state.pathParameters['spaceId'],
                        ),
                      ),
                      GoRoute(
                        path: 'locations/add',
                        builder: (_, state) => AddEditLocationScreen(
                          spaceId: state.pathParameters['spaceId']!,
                        ),
                      ),
                      GoRoute(
                        path: ':locationId',
                        builder: (_, state) => LocationDetailScreen(
                          locationId: state.pathParameters['locationId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            builder: (_, state) => AddEditLocationScreen(
                              spaceId: state.pathParameters['spaceId']!,
                              locationId: state.pathParameters['locationId'],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/items',
                builder: (_, __) => const ItemsListScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (_, state) => AddEditItemScreen(
                      locationId: state.extra as String?,
                    ),
                  ),
                  GoRoute(
                    path: ':itemId',
                    builder: (_, state) => ItemDetailScreen(
                      itemId: state.pathParameters['itemId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => AddEditItemScreen(
                          itemId: state.pathParameters['itemId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfileScreen(),
                routes: [
                  GoRoute(path: 'tags', builder: (_, __) => const TagsListScreen()),
                  GoRoute(path: 'tags/add', builder: (_, __) => const AddEditTagScreen()),
                  GoRoute(
                    path: 'tags/:tagId/edit',
                    builder: (_, state) => AddEditTagScreen(
                      tagId: state.pathParameters['tagId'],
                    ),
                  ),
                  GoRoute(path: 'suites', builder: (_, __) => const SuitesListScreen()),
                  GoRoute(path: 'suites/add', builder: (_, __) => const AddEditSuiteScreen()),
                  GoRoute(
                    path: 'suites/:suiteId',
                    builder: (_, state) => SuiteDetailScreen(
                      suiteId: state.pathParameters['suiteId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => AddEditSuiteScreen(
                          suiteId: state.pathParameters['suiteId'],
                        ),
                      ),
                    ],
                  ),
                  GoRoute(path: 'reminders', builder: (_, __) => const RemindersScreen()),
                  GoRoute(path: 'backup', builder: (_, __) => const BackupScreen()),
                  GoRoute(path: 'settings', builder: (_, __) => const SettingsScreen()),
                ],
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
