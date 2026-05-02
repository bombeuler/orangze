import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/hive_constants.dart';
import '../models/item.dart';
import '../models/location.dart';
import '../models/space.dart';
import '../models/suite.dart';

class SearchResult {
  final String id;
  final String title;
  final String? subtitle;
  final String locationPath;
  final String type; // 'item', 'location', 'suite'
  final String? spaceId;
  final String? locationId;
  final Item? item;

  SearchResult({
    required this.id,
    required this.title,
    this.subtitle,
    required this.locationPath,
    required this.type,
    this.spaceId,
    this.locationId,
    this.item,
  });
}

class SearchService {
  List<SearchResult> search(String query) {
    if (query.trim().isEmpty) return [];
    final lower = query.toLowerCase().trim();

    final results = <SearchResult>[];

    // Search items
    final items = Hive.box<Item>(kItemsBox).values;
    for (final item in items) {
      if (item.name.toLowerCase().contains(lower) ||
          (item.note?.toLowerCase().contains(lower) ?? false)) {
        results.add(SearchResult(
          id: item.id,
          title: item.name,
          subtitle: item.note,
          locationPath: _buildLocationPath(item.locationId),
          type: 'item',
          locationId: item.locationId,
          item: item,
        ));
      }
    }

    // Search locations
    final locations = Hive.box<Location>(kLocationsBox).values;
    for (final location in locations) {
      if (location.name.toLowerCase().contains(lower)) {
        results.add(SearchResult(
          id: location.id,
          title: location.name,
          locationPath: _buildLocationPath(location.id),
          type: 'location',
          spaceId: location.spaceId,
          locationId: location.id,
        ));
      }
    }

    // Search suites
    final suites = Hive.box<Suite>(kSuitesBox).values;
    for (final suite in suites) {
      if (suite.name.toLowerCase().contains(lower)) {
        results.add(SearchResult(
          id: suite.id,
          title: suite.name,
          subtitle: '${suite.memberItemIds.length} items',
          locationPath: '',
          type: 'suite',
        ));
      }
    }

    results.sort((a, b) => a.title.compareTo(b.title));
    return results;
  }

  String _buildLocationPath(String locationId) {
    final parts = <String>[];
    String? currentId = locationId;

    while (currentId != null) {
      final location = Hive.box<Location>(kLocationsBox).get(currentId);
      if (location == null) break;

      parts.insert(0, location.name);
      if (location.parentId != null) {
        currentId = location.parentId;
      } else {
        // Find space name
        final space = Hive.box<Space>(kSpacesBox).get(location.spaceId);
        if (space != null) {
          parts.insert(0, space.name);
        }
        currentId = null;
      }
    }

    return parts.join(' > ');
  }
}
