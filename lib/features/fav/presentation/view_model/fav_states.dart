import 'package:by3ly/core/general_models/general_model.dart';

import '../../data/models/fav_model.dart';

// States are not `const` on purpose: a const instance is identical to the
// previous one, and Cubit.emit drops a state equal to the current state.
sealed class FavStates {}

final class FavInitState extends FavStates {
  @override
  String toString() => 'FavInitState';
}

final class GetFavDataLoading extends FavStates {
  @override
  String toString() => 'GetFavDataLoading';
}

final class GetFavDataSuccess extends FavStates {
  GetFavDataSuccess(this.favDataModel);
  final FavDataModel favDataModel;

  @override
  String toString() => 'GetFavDataSuccess(status: ${favDataModel.status})';
}

final class GetFavDataError extends FavStates {
  GetFavDataError(this.message);
  final String message;

  @override
  String toString() => 'GetFavDataError(message: $message)';
}

final class RemoveProductFromFavLoading extends FavStates {
  @override
  String toString() => 'RemoveProductFromFavLoading';
}

final class RemoveProductFromFavSuccess extends FavStates {
  RemoveProductFromFavSuccess(this.removeProductFromFavModel);
  final GeneralModel removeProductFromFavModel;

  @override
  String toString() => 'RemoveProductFromFavSuccess';
}

final class RemoveProductFromFavError extends FavStates {
  RemoveProductFromFavError(this.message);
  final String message;

  @override
  String toString() => 'RemoveProductFromFavError(message: $message)';
}

final class AddProductToFavLoading extends FavStates {
  @override
  String toString() => 'AddProductToFavLoading';
}

final class AddProductToFavSuccess extends FavStates {
  AddProductToFavSuccess(this.addProductToFavModel);
  final GeneralModel addProductToFavModel;

  @override
  String toString() => 'AddProductToFavSuccess';
}

final class AddProductToFavError extends FavStates {
  AddProductToFavError(this.message);
  final String message;

  @override
  String toString() => 'AddProductToFavError(message: $message)';
}

/// Optimistic toggle (heart updates instantly, reverted on failure).
final class FavToggleOptimistic extends FavStates {
  FavToggleOptimistic(this.productId, this.isNowFavourite);
  final int productId;
  final bool isNowFavourite;

  @override
  String toString() =>
      'FavToggleOptimistic(productId: $productId, '
      'isNowFavourite: $isNowFavourite)';
}

final class FavToggleSuccess extends FavStates {
  FavToggleSuccess(this.productId, this.isNowFavourite, this.message);
  final int productId;
  final bool isNowFavourite;
  final String? message;

  @override
  String toString() =>
      'FavToggleSuccess(productId: $productId, '
      'isNowFavourite: $isNowFavourite)';
}

final class FavToggleError extends FavStates {
  FavToggleError(this.message);
  final String message;

  @override
  String toString() => 'FavToggleError(message: $message)';
}
