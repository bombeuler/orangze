import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/space/space_bloc.dart';
import 'package:orangze/bloc/space/space_event.dart';
import 'package:orangze/bloc/space/space_state.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/location.dart';
import 'package:orangze/data/models/space.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/location_repository.dart';
import 'package:orangze/data/repositories/settings_repository.dart';
import 'package:orangze/data/repositories/space_repository.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_space_test_',
    );
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(kSpaceTypeId)) {
      Hive.registerAdapter(SpaceAdapter());
    }
    if (!Hive.isAdapterRegistered(kLocationTypeId)) {
      Hive.registerAdapter(LocationAdapter());
    }
    if (!Hive.isAdapterRegistered(kItemTypeId)) {
      Hive.registerAdapter(ItemAdapter());
    }
    if (!Hive.isAdapterRegistered(kAppSettingsTypeId)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    await Hive.openBox<Space>(kSpacesBox);
    await Hive.openBox<Location>(kLocationsBox);
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<AppSettings>(kSettingsBox);
  });

  setUp(() async {
    await Hive.box<Space>(kSpacesBox).clear();
    await Hive.box<Location>(kLocationsBox).clear();
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<AppSettings>(kSettingsBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('deleting a space moves its items to the default space', () async {
    await _save('default');
    await _save('source');
    await _saveLocation('destination', 'default');
    await _saveLocation('source-location', 'source');
    await Hive.box<AppSettings>(
      kSettingsBox,
    ).put('singleton', AppSettings(defaultSpaceId: 'default'));
    await Hive.box<Item>(kItemsBox).put(
      'item',
      Item(id: 'item', locationId: 'source-location', name: 'Item'),
    );
    final bloc = _bloc();

    bloc.add(DeleteSpace('source'));
    await bloc.stream.firstWhere((state) => state is SpacesLoaded);

    expect(Hive.box<Space>(kSpacesBox).containsKey('source'), isFalse);
    expect(
      Hive.box<Location>(kLocationsBox).containsKey('source-location'),
      isFalse,
    );
    expect(Hive.box<Item>(kItemsBox).get('item')!.locationId, 'destination');
    await bloc.close();
  });

  test('refuses to delete the default space', () async {
    await _save('default');
    await Hive.box<AppSettings>(
      kSettingsBox,
    ).put('singleton', AppSettings(defaultSpaceId: 'default'));
    final bloc = _bloc();

    bloc.add(DeleteSpace('default'));
    final error =
        await bloc.stream.firstWhere((state) => state is SpaceError)
            as SpaceError;

    expect(error.message, contains('default space'));
    expect(Hive.box<Space>(kSpacesBox).containsKey('default'), isTrue);
    await bloc.close();
  });

  test(
    'creating a space also creates an uncategorized root location',
    () async {
      final bloc = _bloc();

      bloc.add(AddSpace('New space', 1, 2));
      await bloc.stream.firstWhere((state) => state is SpacesLoaded);

      final space = Hive.box<Space>(kSpacesBox).values.single;
      final locations = Hive.box<Location>(kLocationsBox).values.toList();
      expect(space.name, 'New space');
      expect(locations, hasLength(1));
      expect(locations.single.spaceId, space.id);
      expect(locations.single.parentId, isNull);
      expect(locations.single.name, '未归类');
      await bloc.close();
    },
  );

  test(
    'deleting a space removes its photo and its locations photos from disk',
    () async {
      final spacePhoto = File('${tempDirectory.path}/space_photo.jpg');
      final locationPhoto = File('${tempDirectory.path}/location_photo.jpg');
      await spacePhoto.writeAsBytes([1, 2, 3]);
      await locationPhoto.writeAsBytes([4, 5, 6]);
      await _save('default');
      await _saveLocation('destination', 'default');
      await Hive.box<Space>(kSpacesBox).put(
        'source',
        Space(
          id: 'source',
          name: 'Source',
          icon: 1,
          color: 2,
          photoPath: spacePhoto.path,
        ),
      );
      await Hive.box<Location>(kLocationsBox).put(
        'source-location',
        Location(
          id: 'source-location',
          spaceId: 'source',
          name: 'Cabinet',
          photoPath: locationPhoto.path,
        ),
      );
      await Hive.box<AppSettings>(
        kSettingsBox,
      ).put('singleton', AppSettings(defaultSpaceId: 'default'));
      final bloc = _bloc();

      bloc.add(DeleteSpace('source'));
      await bloc.stream.firstWhere((state) => state is SpacesLoaded);

      expect(await spacePhoto.exists(), isFalse);
      expect(await locationPhoto.exists(), isFalse);
      await bloc.close();
    },
  );
}

SpaceBloc _bloc() => SpaceBloc(
  SpaceRepository(),
  LocationRepository(),
  ItemRepository(),
  SettingsRepository(),
);

Future<void> _save(String id) => Hive.box<Space>(
  kSpacesBox,
).put(id, Space(id: id, name: id, icon: 1, color: 2));

Future<void> _saveLocation(String id, String spaceId) => Hive.box<Location>(
  kLocationsBox,
).put(id, Location(id: id, spaceId: spaceId, name: id));
