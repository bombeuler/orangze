import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/bloc/location/location_bloc.dart';
import 'package:orangze/bloc/location/location_event.dart';
import 'package:orangze/bloc/location/location_state.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/app_settings.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/location.dart';
import 'package:orangze/data/repositories/item_repository.dart';
import 'package:orangze/data/repositories/location_repository.dart';
import 'package:orangze/data/repositories/settings_repository.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'orangze_location_test_',
    );
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(kLocationTypeId)) {
      Hive.registerAdapter(LocationAdapter());
    }
    if (!Hive.isAdapterRegistered(kItemTypeId)) {
      Hive.registerAdapter(ItemAdapter());
    }
    if (!Hive.isAdapterRegistered(kAppSettingsTypeId)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    await Hive.openBox<Location>(kLocationsBox);
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<AppSettings>(kSettingsBox);
  });

  setUp(() async {
    await Hive.box<Location>(kLocationsBox).clear();
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<AppSettings>(kSettingsBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('deleting a location only moves its own items', () async {
    await _saveSettings();
    await _saveLocation('destination');
    await _saveLocation('source');
    await _saveLocation('other');
    await Hive.box<Item>(kItemsBox).putAll({
      'source-item': Item(
        id: 'source-item',
        locationId: 'source',
        name: 'Source item',
      ),
      'other-item': Item(
        id: 'other-item',
        locationId: 'other',
        name: 'Other item',
      ),
    });
    final bloc = _bloc();

    bloc.add(DeleteLocation('source'));
    await bloc.stream.firstWhere((state) => state is LocationsLoaded);

    expect(Hive.box<Location>(kLocationsBox).containsKey('source'), isFalse);
    expect(Hive.box<Location>(kLocationsBox).containsKey('other'), isTrue);
    expect(
      Hive.box<Item>(kItemsBox).get('source-item')!.locationId,
      'destination',
    );
    expect(Hive.box<Item>(kItemsBox).get('other-item')!.locationId, 'other');
    await bloc.close();
  });

  test('refuses deletion when no safe destination location exists', () async {
    await _saveSettings();
    await _saveLocation('source');
    final bloc = _bloc();

    bloc.add(DeleteLocation('source'));
    final error =
        await bloc.stream.firstWhere((state) => state is LocationError)
            as LocationError;

    expect(error.message, contains('destination location'));
    expect(Hive.box<Location>(kLocationsBox).containsKey('source'), isTrue);
    await bloc.close();
  });

  test('creates and updates only flat locations', () async {
    final bloc = _bloc();

    bloc.add(AddLocation(name: 'Drawer', spaceId: 'space'));
    await bloc.stream.firstWhere((state) => state is LocationSaved);
    final location = Hive.box<Location>(kLocationsBox).values.single;
    expect(location.parentId, isNull);

    bloc.add(UpdateLocation(id: location.id, name: 'Top drawer'));
    await bloc.stream.firstWhere((state) => state is LocationSaved);
    expect(
      Hive.box<Location>(kLocationsBox).get(location.id)!.parentId,
      isNull,
    );
    await bloc.close();
  });
}

LocationBloc _bloc() =>
    LocationBloc(LocationRepository(), ItemRepository(), SettingsRepository());

Future<void> _saveSettings() => Hive.box<AppSettings>(
  kSettingsBox,
).put('singleton', AppSettings(defaultSpaceId: 'space'));

Future<void> _saveLocation(String id) => Hive.box<Location>(
  kLocationsBox,
).put(id, Location(id: id, spaceId: 'space', name: id));
