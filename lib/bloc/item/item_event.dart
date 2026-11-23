import '../../data/models/item.dart';

abstract class ItemEvent {}

class LoadItems extends ItemEvent {}

class AddItem extends ItemEvent {
  final String? id;
  final String name;
  final String locationId;
  final int quantity;
  final String? note;
  final List<String> tags;
  final DateTime? expiryDate;
  final bool isFrequent;
  final String? identity;
  final String? categoryId;

  AddItem({
    this.id,
    required this.name,
    required this.locationId,
    this.quantity = 1,
    this.note,
    this.tags = const [],
    this.expiryDate,
    this.isFrequent = false,
    this.identity,
    this.categoryId,
  });
}

class UpdateItem extends ItemEvent {
  final Item item;
  final String? previousIdentity;

  UpdateItem(this.item, {this.previousIdentity});
}

class DeleteItem extends ItemEvent {
  final String id;

  DeleteItem(this.id);
}

class DeleteItems extends ItemEvent {
  final List<String> itemIds;

  DeleteItems(this.itemIds);
}

class MoveItem extends ItemEvent {
  final String itemId;
  final String newLocationId;

  MoveItem(this.itemId, this.newLocationId);
}

class MoveItems extends ItemEvent {
  final List<String> itemIds;
  final String newLocationId;

  MoveItems(this.itemIds, this.newLocationId);
}

class CategorizeItems extends ItemEvent {
  final List<String> itemIds;
  final String? categoryId;

  CategorizeItems(this.itemIds, this.categoryId);
}

class SearchItems extends ItemEvent {
  final String query;

  SearchItems(this.query);
}

class FilterItems extends ItemEvent {
  final String? tagId;
  final String? spaceId;
  final bool? showExpired;
  final bool? showExpiringSoon;

  FilterItems({
    this.tagId,
    this.spaceId,
    this.showExpired,
    this.showExpiringSoon,
  });
}
