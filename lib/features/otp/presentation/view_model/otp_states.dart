abstract class OtpStates {}

class OtpInitialState extends OtpStates {
  @override
  String toString() => 'OtpInitialState';
}

class VerifyOtpSubmittingState extends OtpStates {
  @override
  String toString() => 'VerifyOtpSubmittingState';
}

/// The account is activated and signed in. [token] is already persisted;
/// it is empty if the server sent none.
class VerifyOtpSuccessState extends OtpStates {
  VerifyOtpSuccessState({required this.token, this.message});

  final String token;

  /// The server's message, if it sent one.
  final String? message;

  @override
  String toString() => 'VerifyOtpSuccessState(message: $message)';
}

class VerifyOtpErrorState extends OtpStates {
  VerifyOtpErrorState(this.error);
  final String error;

  @override
  String toString() => 'VerifyOtpErrorState(error: $error)';
}

class ResendOtpSubmittingState extends OtpStates {
  @override
  String toString() => 'ResendOtpSubmittingState';
}

/// A new code was sent. [message] is ready to show (server message plus the
/// code when the server echoes it).
class ResendOtpSuccessState extends OtpStates {
  ResendOtpSuccessState(this.message);
  final String message;

  @override
  String toString() => 'ResendOtpSuccessState';
}

class ResendOtpErrorState extends OtpStates {
  ResendOtpErrorState(this.error);
  final String error;

  @override
  String toString() => 'ResendOtpErrorState(error: $error)';
}
