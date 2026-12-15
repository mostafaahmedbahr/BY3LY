abstract class ProductDetailsStates {}

class ProductDetailsInitialState extends ProductDetailsStates {
  @override
  String toString() => 'ProductDetailsInitialState';
}

/// The selected gallery image changed; read it from the cubit.
class ProductDetailsImageChangedState extends ProductDetailsStates {
  @override
  String toString() => 'ProductDetailsImageChangedState';
}

class GetProductDetailsDataLoadingState extends ProductDetailsStates {
  @override
  String toString() => 'GetProductDetailsDataLoadingState';
}

/// The product is loaded; read it from the cubit.
class GetProductDetailsDataSuccessState extends ProductDetailsStates {
  @override
  String toString() => 'GetProductDetailsDataSuccessState';
}

class GetProductDetailsDataErrorState extends ProductDetailsStates {
  GetProductDetailsDataErrorState(this.error);
  final String error;

  @override
  String toString() => 'GetProductDetailsDataErrorState(error: $error)';
}

class RateProductLoadingState extends ProductDetailsStates {
  @override
  String toString() => 'RateProductLoadingState';
}

/// The rating was saved. [message] is the server's, possibly null.
class RateProductSuccessState extends ProductDetailsStates {
  RateProductSuccessState([this.message]);
  final String? message;

  @override
  String toString() => 'RateProductSuccessState(message: $message)';
}

class RateProductErrorState extends ProductDetailsStates {
  RateProductErrorState(this.error);
  final String error;

  @override
  String toString() => 'RateProductErrorState(error: $error)';
}

class PauseResumeAdLoadingState extends ProductDetailsStates {
  @override
  String toString() => 'PauseResumeAdLoadingState';
}

/// The ad was paused or resumed. [message] is the server's, possibly null.
class PauseResumeAdSuccessState extends ProductDetailsStates {
  PauseResumeAdSuccessState({required this.isPaused, this.message});
  final bool isPaused;
  final String? message;

  @override
  String toString() => 'PauseResumeAdSuccessState(isPaused: $isPaused)';
}

class PauseResumeAdErrorState extends ProductDetailsStates {
  PauseResumeAdErrorState(this.error);
  final String error;

  @override
  String toString() => 'PauseResumeAdErrorState(error: $error)';
}
