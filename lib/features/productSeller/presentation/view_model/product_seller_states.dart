abstract class ProductSellerStates {}

class ProductSellerInitialState extends ProductSellerStates {
  @override
  String toString() => 'ProductSellerInitialState';
}

/// The selected tab changed; read it from the cubit.
class SellerTabChangedState extends ProductSellerStates {
  @override
  String toString() => 'SellerTabChangedState';
}

class GetProductSellerDataLoadingState extends ProductSellerStates {
  @override
  String toString() => 'GetProductSellerDataLoadingState';
}

/// The seller and their products are loaded or extended; read them from
/// the cubit.
class GetProductSellerDataSuccessState extends ProductSellerStates {
  @override
  String toString() => 'GetProductSellerDataSuccessState';
}

class GetProductSellerDataErrorState extends ProductSellerStates {
  GetProductSellerDataErrorState(this.error);
  final String error;

  @override
  String toString() => 'GetProductSellerDataErrorState(error: $error)';
}

/// The next page is loading; the seller and products already shown stay.
class GetProductSellerDataPaginatingState extends ProductSellerStates {
  @override
  String toString() => 'GetProductSellerDataPaginatingState';
}

/// The next page failed; the products already shown stay.
class GetProductSellerDataPaginationErrorState extends ProductSellerStates {
  GetProductSellerDataPaginationErrorState(this.error);
  final String error;

  @override
  String toString() =>
      'GetProductSellerDataPaginationErrorState(error: $error)';
}
