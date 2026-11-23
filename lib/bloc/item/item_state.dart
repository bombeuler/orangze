import '../../data/models/item.dart';

abstract class ItemState {}

class ItemInitial extends ItemState {}

class ItemLoading extends ItemState {}

class ItemsLoaded extends ItemState {
  final List<Item> items;
  final List<Item> filteredItems;
  final bool isFiltered;

  ItemsLoaded(this.items, {List<Item>? filteredItems, this.isFiltered = false})
    : filteredItems = filteredItems ?? items;
}

class ItemError extends ItemState {
  final String message;

  ItemError(this.message);
}

class ItemSaved extends ItemState {}

enum ItemOperation { deleted, moved, categorized }

class ItemOperationCompleted extends ItemState {
  ItemOperationCompleted(this.operation, this.count);

  final ItemOperation operation;
  final int count;
}
