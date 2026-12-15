abstract class HowToMakePurchaseStates {}

class HowToMakePurchaseInitial extends HowToMakePurchaseStates {}

class HowToMakePurchaseLoading extends HowToMakePurchaseStates {}

class HowToMakePurchaseSuccess extends HowToMakePurchaseStates {}

class HowToMakePurchaseError extends HowToMakePurchaseStates {
  HowToMakePurchaseError(this.error);

  final String error;

  @override
  String toString() => 'HowToMakePurchaseError(error: $error)';
}
