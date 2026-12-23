import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/item.dart';
import '../models/location.dart';
import '../models/space.dart';
import '../models/suite.dart';
import '../models/tag.dart';

enum SearchResultType { item, location, space, suite }

class SearchResult {
  final String id;
  final String title;
  final String? subtitle;
  final String locationPath;
  final SearchResultType type;
  final int? itemCount;
  final String? spaceId;
  final String? locationId;
  final Item? item;

  SearchResult({
    required this.id,
    required this.title,
    this.subtitle,
    required this.locationPath,
    required this.type,
    this.itemCount,
    this.spaceId,
    this.locationId,
    this.item,
  });
}

class SearchService {
  List<SearchResult> search(String query, {String? identity, String? tagId}) {
    if (query.trim().isEmpty) return [];
    final lower = query.toLowerCase().trim();

    final results = <SearchResult>[];

    final spaces = Hive.box<Space>(kSpacesBox).values.toList();
    final spacesById = {for (final space in spaces) space.id: space};
    final locations = Hive.box<Location>(kLocationsBox).values.toList();
    final locationsById = {
      for (final location in locations) location.id: location,
    };
    final tagsById = {
      for (final tag in Hive.box<Tag>(kTagsBox).values) tag.id: tag,
    };

    for (final space in spaces) {
      if (space.name.toLowerCase().contains(lower)) {
        results.add(
          SearchResult(
            id: space.id,
            title: space.name,
            locationPath: '',
            type: SearchResultType.space,
            spaceId: space.id,
          ),
        );
      }
    }

    final items = Hive.box<Item>(kItemsBox).values;
    for (final item in items) {
      if (identity != null && item.identity != identity) continue;
      if (tagId != null && !item.tags.contains(tagId)) continue;
      if (item.name.toLowerCase().contains(lower) ||
          (item.note?.toLowerCase().contains(lower) ?? false) ||
          item.tags.any(
            (itemTagId) =>
                tagsById[itemTagId]?.name.toLowerCase().contains(lower) ??
                false,
          )) {
        results.add(
          SearchResult(
            id: item.id,
            title: item.name,
            subtitle: item.note,
            locationPath: _buildLocationPath(
              item.locationId,
              locationsById,
              spacesById,
            ),
            type: SearchResultType.item,
            locationId: item.locationId,
            item: item,
          ),
        );
      }
    }

    // Search locations
    for (final location in locations) {
      if (location.name.toLowerCase().contains(lower)) {
        results.add(
          SearchResult(
            id: location.id,
            title: location.name,
            locationPath: _buildLocationPath(
              location.id,
              locationsById,
              spacesById,
            ),
            type: SearchResultType.location,
            spaceId: location.spaceId,
            locationId: location.id,
          ),
        );
      }
    }

    // Search suites
    final suites = Hive.box<Suite>(kSuitesBox).values;
    for (final suite in suites) {
      if (identity != null && suite.identity != identity) continue;
      if (suite.name.toLowerCase().contains(lower)) {
        results.add(
          SearchResult(
            id: suite.id,
            title: suite.name,
            itemCount: suite.memberItemIds.length,
            locationPath: '',
            type: SearchResultType.suite,
          ),
        );
      }
    }

    results.sort((a, b) {
      final aRank = _matchRank(a.title, lower);
      final bRank = _matchRank(b.title, lower);
      return aRank == bRank
          ? a.title.compareTo(b.title)
          : aRank.compareTo(bRank);
    });
    return results;
  }

  int _matchRank(String title, String query) {
    final lower = title.toLowerCase();
    if (lower == query) return 0;
    if (lower.startsWith(query)) return 1;
    return 2;
  }

  String _buildLocationPath(
    String locationId,
    Map<String, Location> locationsById,
    Map<String, Space> spacesById,
  ) {
    final location = locationsById[locationId];
    if (location == null) return '';
    final space = spacesById[location.spaceId];
    return space == null ? location.name : '${space.name} > ${location.name}';
  }
}
