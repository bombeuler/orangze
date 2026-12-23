import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orangze/core/constants/hive_constants.dart';
import 'package:orangze/data/models/item.dart';
import 'package:orangze/data/models/location.dart';
import 'package:orangze/data/models/space.dart';
import 'package:orangze/data/models/suite.dart';
import 'package:orangze/data/models/tag.dart';
import 'package:orangze/data/services/search_service.dart';

void main() {
  late Directory temporaryDirectory;

  setUpAll(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'orangze_search_',
    );
    Hive.init(temporaryDirectory.path);
    if (!Hive.isAdapterRegistered(kItemTypeId)) {
      Hive.registerAdapter(ItemAdapter());
    }
    if (!Hive.isAdapterRegistered(kLocationTypeId)) {
      Hive.registerAdapter(LocationAdapter());
    }
    if (!Hive.isAdapterRegistered(kSpaceTypeId)) {
      Hive.registerAdapter(SpaceAdapter());
    }
    if (!Hive.isAdapterRegistered(kSuiteTypeId)) {
      Hive.registerAdapter(SuiteAdapter());
    }
    if (!Hive.isAdapterRegistered(kTagTypeId)) {
      Hive.registerAdapter(TagAdapter());
    }
    await Hive.openBox<Item>(kItemsBox);
    await Hive.openBox<Location>(kLocationsBox);
    await Hive.openBox<Space>(kSpacesBox);
    await Hive.openBox<Suite>(kSuitesBox);
    await Hive.openBox<Tag>(kTagsBox);
  });

  setUp(() async {
    await Hive.box<Item>(kItemsBox).clear();
    await Hive.box<Location>(kLocationsBox).clear();
    await Hive.box<Space>(kSpacesBox).clear();
    await Hive.box<Suite>(kSuitesBox).clear();
    await Hive.box<Tag>(kTagsBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await temporaryDirectory.delete(recursive: true);
  });

  test(
    'searches spaces, locations, items and suites within identity scope',
    () async {
      await Hive.box<Space>(kSpacesBox).put(
        'space',
        Space(id: 'space', name: 'Travel locker', icon: 0, color: 0),
      );
      await Hive.box<Location>(kLocationsBox).put(
        'location',
        Location(id: 'location', spaceId: 'space', name: 'Travel shelf'),
      );
      await Hive.box<Item>(kItemsBox).put(
        'item-a',
        Item(
          id: 'item-a',
          name: 'Travel bag',
          locationId: 'location',
          identity: 'Saphira',
        ),
      );
      await Hive.box<Item>(kItemsBox).put(
        'item-b',
        Item(
          id: 'item-b',
          name: 'Travel charger',
          locationId: 'location',
          identity: 'Bombeuler',
        ),
      );
      await Hive.box<Suite>(kSuitesBox).put(
        'suite',
        Suite(id: 'suite', name: 'Travel kit', identity: 'Saphira'),
      );

      final results = SearchService().search('travel', identity: 'Saphira');

      expect(
        results.map((result) => result.type),
        containsAll(<SearchResultType>[
          SearchResultType.space,
          SearchResultType.location,
          SearchResultType.item,
          SearchResultType.suite,
        ]),
      );
      expect(results.where((result) => result.id == 'item-b'), isEmpty);
      expect(
        results.firstWhere((result) => result.id == 'item-a').locationPath,
        'Travel locker > Travel shelf',
      );
    },
  );

  test('prioritizes an exact title match over a partial match', () async {
    await Hive.box<Space>(
      kSpacesBox,
    ).put('exact', Space(id: 'exact', name: 'Travel', icon: 0, color: 0));
    await Hive.box<Space>(kSpacesBox).put(
      'partial',
      Space(id: 'partial', name: 'Travel locker', icon: 0, color: 0),
    );

    final results = SearchService().search('travel');

    expect(results.first.id, 'exact');
  });

  test('searches by tag name and filters items by tag', () async {
    await Hive.box<Tag>(
      kTagsBox,
    ).put('travel', Tag(id: 'travel', name: 'Travel', color: 0));
    await Hive.box<Item>(kItemsBox).putAll({
      'tagged': Item(
        id: 'tagged',
        name: 'Adapter',
        locationId: 'location',
        tags: ['travel'],
      ),
      'untagged': Item(id: 'untagged', name: 'Cable', locationId: 'location'),
    });

    expect(
      SearchService().search('travel').map((result) => result.id),
      contains('tagged'),
    );
    expect(
      SearchService()
          .search('adapter', tagId: 'travel')
          .map((result) => result.id),
      contains('tagged'),
    );
    expect(
      SearchService()
          .search('cable', tagId: 'travel')
          .map((result) => result.id),
      isNot(contains('untagged')),
    );
  });
}
