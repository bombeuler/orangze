import '../repositories/category_repository.dart';
import '../repositories/daily_suite_plan_repository.dart';
import '../repositories/item_repository.dart';
import '../repositories/location_repository.dart';
import '../repositories/reminder_repository.dart';
import '../repositories/suite_repository.dart';
import 'image_service.dart';

class BulkMoveResult {
  const BulkMoveResult({
    required this.movedIds,
    required this.unchangedIds,
    required this.missingIds,
  });

  final Set<String> movedIds;
  final Set<String> unchangedIds;
  final Set<String> missingIds;
}

class BulkDeleteResult {
  const BulkDeleteResult({required this.deletedIds, required this.missingIds});

  final Set<String> deletedIds;
  final Set<String> missingIds;
}

class BulkCategorizeResult {
  const BulkCategorizeResult({
    required this.categorizedIds,
    required this.unchangedIds,
    required this.missingIds,
  });

  final Set<String> categorizedIds;
  final Set<String> unchangedIds;
  final Set<String> missingIds;
}

/// Coordinates item mutations that must keep references in other boxes valid.
class ItemBulkService {
  ItemBulkService(
    this._items,
    this._locations,
    this._categories,
    this._suites,
    this._plans,
    this._reminders,
    this._images,
  );

  final ItemRepository _items;
  final LocationRepository _locations;
  final CategoryRepository _categories;
  final SuiteRepository _suites;
  final DailySuitePlanRepository _plans;
  final ReminderRepository _reminders;
  final ImageService _images;

  Future<BulkMoveResult> moveItems(
    Iterable<String> itemIds,
    String destinationLocationId,
  ) async {
    if (_locations.getById(destinationLocationId) == null) {
      throw ArgumentError.value(
        destinationLocationId,
        'destinationLocationId',
        'Destination location does not exist.',
      );
    }

    final requestedIds = itemIds.toSet();
    final movedIds = <String>{};
    final unchangedIds = <String>{};
    final missingIds = <String>{};
    for (final id in requestedIds) {
      final item = _items.getById(id);
      if (item == null) {
        missingIds.add(id);
      } else if (item.locationId == destinationLocationId) {
        unchangedIds.add(id);
      } else {
        movedIds.add(id);
      }
    }
    await _items.moveItems(movedIds.toList(), destinationLocationId);
    return BulkMoveResult(
      movedIds: movedIds,
      unchangedIds: unchangedIds,
      missingIds: missingIds,
    );
  }

  Future<BulkCategorizeResult> categorizeItems(
    Iterable<String> itemIds,
    String? destinationCategoryId,
  ) async {
    if (destinationCategoryId != null &&
        _categories.getById(destinationCategoryId) == null) {
      throw ArgumentError.value(
        destinationCategoryId,
        'destinationCategoryId',
        'Destination category does not exist.',
      );
    }

    final requestedIds = itemIds.toSet();
    final categorizedIds = <String>{};
    final unchangedIds = <String>{};
    final missingIds = <String>{};
    for (final id in requestedIds) {
      final item = _items.getById(id);
      if (item == null) {
        missingIds.add(id);
      } else if (item.categoryId == destinationCategoryId) {
        unchangedIds.add(id);
      } else {
        categorizedIds.add(id);
      }
    }
    await _items.setCategoryForItems(categorizedIds, destinationCategoryId);
    return BulkCategorizeResult(
      categorizedIds: categorizedIds,
      unchangedIds: unchangedIds,
      missingIds: missingIds,
    );
  }

  Future<BulkDeleteResult> deleteItems(Iterable<String> itemIds) async {
    final requestedIds = itemIds.toSet();
    final existingIds = <String>{};
    final missingIds = <String>{};
    for (final id in requestedIds) {
      (_items.getById(id) == null ? missingIds : existingIds).add(id);
    }
    if (existingIds.isEmpty) {
      return BulkDeleteResult(deletedIds: const {}, missingIds: missingIds);
    }

    await _suites.removeItemsFromAllSuites(existingIds);
    await _plans.removeItemsFromAllPlans(existingIds);
    await _reminders.detachItems(existingIds);
    for (final id in existingIds) {
      await _images.deleteImagesByItemId(id);
    }
    await _items.deleteAll(existingIds);
    return BulkDeleteResult(deletedIds: existingIds, missingIds: missingIds);
  }
}
