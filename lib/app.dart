import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/space_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/item_repository.dart';
import 'data/repositories/item_image_repository.dart';
import 'data/repositories/tag_repository.dart';
import 'data/repositories/suite_repository.dart';
import 'data/repositories/reminder_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/daily_suite_plan_repository.dart';
import 'data/services/search_service.dart';
import 'data/services/image_service.dart';
import 'data/services/identity_service.dart';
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
import 'bloc/item/item_state.dart';
import 'bloc/tag/tag_bloc.dart';
import 'bloc/tag/tag_event.dart';
import 'bloc/suite/suite_bloc.dart';
import 'bloc/suite/suite_event.dart';
import 'bloc/reminder/reminder_bloc.dart';
import 'bloc/reminder/reminder_event.dart';
import 'bloc/category/category_bloc.dart';
import 'bloc/category/category_event.dart';
import 'bloc/category/category_state.dart';
import 'bloc/tag/tag_state.dart';
import 'bloc/quick_record/quick_record_bloc.dart';
import 'bloc/quick_record/quick_record_state.dart';
import 'l10n/l10n.dart';
import 'ui/shell/main_shell.dart';
import 'ui/home/screens/spaces_list_screen.dart';
import 'ui/home/screens/location_tree_screen.dart';
import 'ui/home/screens/space_items_screen.dart';
import 'ui/home/screens/add_edit_space_screen.dart';
import 'ui/home/screens/add_edit_location_screen.dart';
import 'ui/items/screens/items_list_screen.dart';
import 'ui/items/screens/item_detail_screen.dart';
import 'ui/items/screens/add_edit_item_screen.dart';
import 'ui/profile/screens/profile_screen.dart';
import 'ui/profile/screens/tags_list_screen.dart';
import 'ui/profile/screens/suites_hub_screen.dart';
import 'ui/profile/screens/suite_detail_screen.dart';
import 'ui/profile/screens/add_edit_suite_screen.dart';
import 'ui/profile/screens/reminders_screen.dart';
import 'ui/profile/screens/categories_screen.dart';
import 'ui/profile/screens/backup_screen.dart';
import 'ui/profile/screens/identities_screen.dart';
import 'ui/profile/screens/appearance_screen.dart';
import 'ui/profile/screens/language_screen.dart';
import 'ui/profile/screens/about_screen.dart';

class OrangzeApp extends StatelessWidget {
  const OrangzeApp({super.key});

  static final GoRouter _router = _buildRouter();

  @override
  Widget build(BuildContext context) {
    final settingsRepo = SettingsRepository();
    final searchService = SearchService();
    final imageService = ImageService();
    final backupService = BackupService();
    final spaceRepo = SpaceRepository();
    final locationRepo = LocationRepository();
    final itemRepo = ItemRepository();
    final itemImageRepo = ItemImageRepository();
    final tagRepo = TagRepository();
    final suiteRepo = SuiteRepository();
    final dailySuitePlanRepo = DailySuitePlanRepository();
    final identityService = IdentityService(
      settingsRepo,
      itemRepo,
      suiteRepo,
      dailySuitePlanRepo,
    );
    final reminderRepo = ReminderRepository();
    final categoryRepo = CategoryRepository();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: backupService),
        RepositoryProvider.value(value: searchService),
        RepositoryProvider.value(value: imageService),
        RepositoryProvider.value(value: identityService),
        RepositoryProvider.value(value: itemImageRepo),
        RepositoryProvider.value(value: dailySuitePlanRepo),
        RepositoryProvider.value(value: tagRepo),
        RepositoryProvider.value(value: categoryRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsBloc(settingsRepo)..add(LoadSettings()),
          ),
          BlocProvider(
            create: (_) => SpaceBloc(
              spaceRepo,
              locationRepo,
              itemRepo,
              settingsRepo,
              imageService,
            )..add(LoadSpaces()),
          ),
          BlocProvider(
            create: (_) => LocationBloc(
              locationRepo,
              itemRepo,
              settingsRepo,
              imageService,
            )..add(LoadLocations()),
          ),
          BlocProvider(
            create: (_) => ItemBloc(
              itemRepo,
              locationRepo,
              suiteRepo,
              dailySuitePlanRepo,
              reminderRepo,
              categoryRepo,
              imageService,
            )..add(LoadItems()),
          ),
          BlocProvider(
            create: (_) => TagBloc(tagRepo, itemRepo)..add(LoadTags()),
          ),
          BlocProvider(
            create: (_) =>
                SuiteBloc(suiteRepo, itemRepo, dailySuitePlanRepo, settingsRepo)
                  ..add(LoadSuites()),
          ),
          BlocProvider(
            create: (_) => ReminderBloc(reminderRepo)..add(LoadReminders()),
          ),
          BlocProvider(
            create: (_) =>
                CategoryBloc(categoryRepo, itemRepo)..add(LoadCategories()),
          ),
          BlocProvider(
            create: (_) => QuickRecordBloc(QuickRecordState.initial()),
          ),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            ThemeMode themeMode = ThemeMode.system;
            Locale locale = const Locale('zh');
            int themeColorIndex = 0;

            if (state is SettingsLoaded) {
              themeMode = ThemeMode.values.elementAt(
                state.settings.themeMode.clamp(0, 2),
              );
              themeColorIndex = state.settings
                  .themeColorIndexFor(state.settings.activeIdentity)
                  .clamp(0, AppTheme.palettes.length - 1);
              if (state.settings.locale != null) {
                locale = Locale(state.settings.locale!);
              }
            }

            return MultiBlocListener(
              listeners: [
                BlocListener<SettingsBloc, SettingsState>(
                  listenWhen: (previous, current) =>
                      previous is SettingsLoaded &&
                      current is SettingsLoaded &&
                      previous.settings.activeIdentity !=
                          current.settings.activeIdentity,
                  listener: (context, _) {
                    context.read<ItemBloc>().add(LoadItems());
                    context.read<SuiteBloc>().add(LoadSuites());
                  },
                ),
                BlocListener<CategoryBloc, CategoryState>(
                  listenWhen: (_, current) => current is CategoryChanged,
                  listener: (context, _) {
                    context.read<ItemBloc>().add(LoadItems());
                  },
                ),
                BlocListener<TagBloc, TagState>(
                  listenWhen: (_, current) => current is TagChanged,
                  listener: (context, _) {
                    context.read<ItemBloc>().add(LoadItems());
                  },
                ),
                BlocListener<ItemBloc, ItemState>(
                  listenWhen: (_, current) =>
                      current is ItemSaved ||
                      (current is ItemOperationCompleted &&
                          current.operation == ItemOperation.deleted),
                  listener: (context, _) {
                    context.read<SuiteBloc>().add(LoadSuites());
                  },
                ),
              ],
              child: MaterialApp.router(
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context).appTitle,
                theme: AppTheme.light(themeColorIndex),
                darkTheme: AppTheme.dark(themeColorIndex),
                themeMode: themeMode,
                locale: locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [Locale('en'), Locale('zh')],
                routerConfig: _router,
              ),
            );
          },
        ),
      ),
    );
  }

  static GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/spaces',
      routes: [
        GoRoute(
          path: '/identities',
          builder: (_, _) => const IdentitiesScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/spaces',
              pageBuilder: (_, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: const SpacesListScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (_, _) => const AddEditSpaceScreen(),
                ),
                GoRoute(
                  path: ':spaceId',
                  builder: (_, state) => SpaceItemsScreen(
                    spaceId: state.pathParameters['spaceId']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'locations',
                      builder: (_, state) => LocationTreeScreen(
                        spaceId: state.pathParameters['spaceId']!,
                      ),
                    ),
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
                      path: ':locationId/edit',
                      builder: (_, state) => AddEditLocationScreen(
                        spaceId: state.pathParameters['spaceId']!,
                        locationId: state.pathParameters['locationId'],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            GoRoute(
              path: '/suites',
              pageBuilder: (_, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: const SuitesHubScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (_, _) => const AddEditSuiteScreen(),
                ),
                GoRoute(
                  path: ':suiteId',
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
              ],
            ),

            GoRoute(
              path: '/items',
              pageBuilder: (_, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: ItemsListScreen(
                  initialQuickFilter: parseItemQuickFilter(
                    state.uri.queryParameters['filter'],
                  ),
                  autoFocusSearch:
                      state.uri.queryParameters['focusSearch'] == '1',
                ),
              ),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (_, state) =>
                      AddEditItemScreen(locationId: state.extra as String?),
                ),
                GoRoute(
                  path: ':itemId',
                  builder: (_, state) =>
                      ItemDetailScreen(itemId: state.pathParameters['itemId']!),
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

            GoRoute(
              path: '/profile',
              pageBuilder: (_, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: const ProfileScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'tags',
                  builder: (_, _) => const TagsListScreen(),
                ),
                GoRoute(
                  path: 'tags/add',
                  builder: (_, _) => const AddEditTagScreen(),
                ),
                GoRoute(
                  path: 'tags/:tagId/edit',
                  builder: (_, state) =>
                      AddEditTagScreen(tagId: state.pathParameters['tagId']),
                ),
                GoRoute(
                  path: 'categories',
                  builder: (_, _) => const CategoriesScreen(),
                ),
                GoRoute(
                  path: 'reminders',
                  builder: (_, _) => const RemindersScreen(),
                ),
                GoRoute(
                  path: 'backup',
                  builder: (_, _) => const BackupScreen(),
                ),
                GoRoute(
                  path: 'appearance',
                  builder: (_, _) => const AppearanceScreen(),
                ),
                GoRoute(
                  path: 'language',
                  builder: (_, _) => const LanguageScreen(),
                ),
                GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
