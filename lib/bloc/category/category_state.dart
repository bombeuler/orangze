import '../../data/models/category.dart';

abstract class CategoryState {}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoriesLoaded extends CategoryState {
  final List<Category> categories;

  CategoriesLoaded(this.categories);
}

class CategoryChanged extends CategoryState {}

class CategoryError extends CategoryState {
  final String message;

  CategoryError(this.message);
}
