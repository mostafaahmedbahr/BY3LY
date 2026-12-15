abstract class WalletStates {}

class WalletInitialState extends WalletStates {
  @override
  String toString() => 'WalletInitialState';
}

class GetWalletHistoryLoadingState extends WalletStates {
  @override
  String toString() => 'GetWalletHistoryLoadingState';
}

/// The history is loaded; read it from the cubit.
class GetWalletHistorySuccessState extends WalletStates {
  @override
  String toString() => 'GetWalletHistorySuccessState';
}

class GetWalletHistoryErrorState extends WalletStates {
  GetWalletHistoryErrorState(this.error);
  final String error;

  @override
  String toString() => 'GetWalletHistoryErrorState(error: $error)';
}

/// A top-up request is in flight.
class TopUpSubmittingState extends WalletStates {
  @override
  String toString() => 'TopUpSubmittingState';
}

/// The top-up was received for review. [message] is the server's,
/// possibly empty.
class TopUpSuccessState extends WalletStates {
  TopUpSuccessState(this.message);
  final String message;

  @override
  String toString() => 'TopUpSuccessState';
}

class TopUpErrorState extends WalletStates {
  TopUpErrorState(this.error);
  final String error;

  @override
  String toString() => 'TopUpErrorState(error: $error)';
}
