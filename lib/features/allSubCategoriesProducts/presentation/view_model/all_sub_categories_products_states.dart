sealed class AllSubCategoriesProductsStates {
  const AllSubCategoriesProductsStates();
}

final class AllSubCategoriesProductsInitState
    extends AllSubCategoriesProductsStates {
  const AllSubCategoriesProductsInitState();

  @override
  String toString() => 'AllSubCategoriesProductsInitState';
}

/// Page 1 is loading (after opening, a retry or a filter change).
final class GetAllSubCategoriesProductsLoading
    extends AllSubCategoriesProductsStates {
  const GetAllSubCategoriesProductsLoading();

  @override
  String toString() => 'GetAllSubCategoriesProductsLoading';
}

final class GetAllSubCategoriesProductsSuccess
    extends AllSubCategoriesProductsStates {
  const GetAllSubCategoriesProductsSuccess();

  @override
  String toString() => 'GetAllSubCategoriesProductsSuccess';
}

final class GetAllSubCategoriesProductsError
    extends AllSubCategoriesProductsStates {
  const GetAllSubCategoriesProductsError(this.message);

  final String message;

  @override
  String toString() => 'GetAllSubCategoriesProductsError(message: $message)';
}

/// Next page is loading; already loaded products stay visible.
final class GetAllSubCategoriesProductsPaginating
    extends AllSubCategoriesProductsStates {
  const GetAllSubCategoriesProductsPaginating();

  @override
  String toString() => 'GetAllSubCategoriesProductsPaginating';
}

/// Next page failed; loaded products stay visible and the footer shows retry.
final class GetAllSubCategoriesProductsPaginationError
    extends AllSubCategoriesProductsStates {
  const GetAllSubCategoriesProductsPaginationError(this.message);

  final String message;

  @override
  String toString() =>
      'GetAllSubCategoriesProductsPaginationError(message: $message)';
}
