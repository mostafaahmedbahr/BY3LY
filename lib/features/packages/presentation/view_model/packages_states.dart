abstract class PackagesStates {}

class PackagesInitialState extends PackagesStates {
  @override
  String toString() => 'PackagesInitialState';
}

class PackagesDurationChangedState extends PackagesStates {
  @override
  String toString() => 'PackagesDurationChangedState';
}

class GetPackagesLoadingState extends PackagesStates {
  @override
  String toString() => 'GetPackagesLoadingState';
}

/// The packages are loaded; read them from the cubit.
class GetPackagesSuccessState extends PackagesStates {
  @override
  String toString() => 'GetPackagesSuccessState';
}

class GetPackagesErrorState extends PackagesStates {
  GetPackagesErrorState(this.error);
  final String error;

  @override
  String toString() => 'GetPackagesErrorState(error: $error)';
}

/// A checkout for [packageId] is in flight.
class SubscribePackageSubmittingState extends PackagesStates {
  SubscribePackageSubmittingState(this.packageId);
  final int packageId;

  @override
  String toString() => 'SubscribePackageSubmittingState(packageId: $packageId)';
}

/// The checkout went through. [message] is the server's, possibly empty.
class SubscribePackageSuccessState extends PackagesStates {
  SubscribePackageSuccessState(this.message);
  final String message;

  @override
  String toString() => 'SubscribePackageSuccessState';
}

class SubscribePackageErrorState extends PackagesStates {
  SubscribePackageErrorState(this.error);
  final String error;

  @override
  String toString() => 'SubscribePackageErrorState(error: $error)';
}

class GetPaymentMethodsLoadingState extends PackagesStates {
  @override
  String toString() => 'GetPaymentMethodsLoadingState';
}

/// The payment methods are loaded; read them from the cubit.
class GetPaymentMethodsSuccessState extends PackagesStates {
  @override
  String toString() => 'GetPaymentMethodsSuccessState';
}

class GetPaymentMethodsErrorState extends PackagesStates {
  GetPaymentMethodsErrorState(this.error);
  final String error;

  @override
  String toString() => 'GetPaymentMethodsErrorState(error: $error)';
}

class PaymentMethodSelectedState extends PackagesStates {
  @override
  String toString() => 'PaymentMethodSelectedState';
}

class ReceiptPickedState extends PackagesStates {
  @override
  String toString() => 'ReceiptPickedState';
}
