import '../../data/models/all_categories_model.dart';

sealed class AllCategoriesStates {}

class AllCategoriesInitState extends AllCategoriesStates {
  @override
  String toString() => 'AllCategoriesInitState';
}

class GetAllCategoriesLoading extends AllCategoriesStates {
  @override
  String toString() => 'GetAllCategoriesLoading';
}

class GetAllCategoriesSuccess extends AllCategoriesStates {
  GetAllCategoriesSuccess(this.categories);
  final List<MainCategory> categories;

  @override
  String toString() =>
      'GetAllCategoriesSuccess(categories: ${categories.length})';
}

class GetAllCategoriesError extends AllCategoriesStates {
  GetAllCategoriesError(this.message);
  final String message;

  @override
  String toString() => 'GetAllCategoriesError(message: $message)';
}
