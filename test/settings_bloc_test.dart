import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/settings/settings_bloc.dart';
import 'package:orangze/bloc/settings/settings_event.dart';
import 'package:orangze/bloc/settings/settings_state.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/space.dart';
import 'package:orangze/data/repositories/settings_repository.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_settings_test_',
    );
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(kAppSettingsTypeId)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(kSpaceTypeId)) {
      Hive.registerAdapter(SpaceAdapter());
    }
    await Hive.openBox<AppSettings>(kSettingsBox);
    await Hive.openBox<Space>(kSpacesBox);
  });

  setUp(() async {
    await Hive.box<AppSettings>(kSettingsBox).clear();
    await Hive.box<Space>(kSpacesBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('changing the theme persists only appearance preferences', () async {
    await Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(defaultSpaceId: 'space', themeColorIndex: 0),
    );
    await Hive.box<Space>(kSpacesBox).put(
      'space',
      Space(id: 'space', name: 'Space', icon: 1, color: 0xFF112233),
    );
    final bloc = SettingsBloc(SettingsRepository());

    bloc.add(UpdateThemeColor(8));
    await bloc.stream.firstWhere((state) => state is SettingsLoaded);

    expect(SettingsRepository().get()!.themeColorIndex, 8);
    expect(Hive.box<Space>(kSpacesBox).get('space')!.color, 0xFF112233);
    await bloc.close();
  });

  test('migrates the legacy palette to every identity', () {
    Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(
        identities: ['Me', 'Family'],
        activeIdentity: 'Family',
        themeColorIndex: 8,
        identityAvatars: [null, null],
      ),
    );

    final settings = SettingsRepository().get()!;

    expect(settings.identityThemeColorIndexes, [8, 8]);
    expect(settings.themeColorIndexFor('Me'), 8);
    expect(settings.themeColorIndexFor('Family'), 8);
  });

  test('stores a palette for only the active identity', () async {
    await Hive.box<AppSettings>(kSettingsBox).put(
      'singleton',
      AppSettings(
        identities: ['Me', 'Family'],
        activeIdentity: 'Me',
        themeColorIndex: 0,
        identityAvatars: [null, null],
        identityThemeColorIndexes: [1, 2],
      ),
    );
    final bloc = SettingsBloc(SettingsRepository());

    bloc.add(UpdateThemeColor(8));
    await bloc.stream.firstWhere((state) => state is SettingsLoaded);
    bloc.add(SwitchActiveIdentity('Family'));
    await bloc.stream.firstWhere((state) => state is SettingsLoaded);

    final settings = SettingsRepository().get()!;
    expect(settings.identityThemeColorIndexes, [8, 2]);
    expect(settings.themeColorIndexFor(settings.activeIdentity), 2);
    await bloc.close();
  });
}
