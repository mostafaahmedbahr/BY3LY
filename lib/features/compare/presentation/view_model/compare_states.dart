import '../../data/models/compare_model.dart';

// States are not `const` on purpose: a const instance is identical to the
// previous one, and Cubit.emit drops a state equal to the current state.
sealed class CompareStates {}

final class CompareInitial extends CompareStates {}

/// Products were added to or removed from the compare basket.
final class CompareBasketChanged extends CompareStates {
  CompareBasketChanged(this.productIds);
  final List<int> productIds;
}

final class CompareLoading extends CompareStates {}

final class CompareLoaded extends CompareStates {
  CompareLoaded(this.products);
  final List<CompareProduct> products;
}

final class CompareLoadFailed extends CompareStates {
  CompareLoadFailed(this.message);
  final String message;
}
