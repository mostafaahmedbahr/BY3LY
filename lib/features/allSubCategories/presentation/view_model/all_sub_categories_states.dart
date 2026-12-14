import '../../data/models/all_sub_categories_model.dart';

sealed class AllSubCategoriesStates {}

class AllSubCategoriesInitState extends AllSubCategoriesStates {
  @override
  String toString() => 'AllSubCategoriesInitState';
}

class GetAllSubCategoriesLoading extends AllSubCategoriesStates {
  GetAllSubCategoriesLoading(this.categoryId);
  final int categoryId;

  @override
  String toString() => 'GetAllSubCategoriesLoading(categoryId: $categoryId)';
}

class GetAllSubCategoriesSuccess extends AllSubCategoriesStates {
  GetAllSubCategoriesSuccess(this.categoryId, this.subCategories);
  final int categoryId;
  final List<SubCategory> subCategories;

  @override
  String toString() =>
      'GetAllSubCategoriesSuccess(categoryId: $categoryId, '
      'subCategories: ${subCategories.length})';
}

class GetAllSubCategoriesError extends AllSubCategoriesStates {
  GetAllSubCategoriesError(this.categoryId, this.message);
  final int categoryId;
  final String message;

  @override
  String toString() =>
      'GetAllSubCategoriesError(categoryId: $categoryId, message: $message)';
}
