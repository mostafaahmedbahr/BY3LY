abstract class LoginStates {}

class LoginInitialState extends LoginStates {
  @override
  String toString() => 'LoginInitialState';
}

class LoginPasswordVisibilityChangedState extends LoginStates {
  @override
  String toString() => 'LoginPasswordVisibilityChangedState';
}

class LoginSubmittingState extends LoginStates {
  @override
  String toString() => 'LoginSubmittingState';
}

/// Signed in to an activated account; the token is already persisted.
class LoginSuccessState extends LoginStates {
  LoginSuccessState({required this.token, this.message});

  final String token;

  /// The server's message, if it sent one.
  final String? message;

  @override
  String toString() => 'LoginSuccessState(message: $message)';
}

/// The account exists but isn't activated yet: the listener opens the OTP
/// screen for [email].
class LoginNotActivatedState extends LoginStates {
  LoginNotActivatedState({required this.email});

  final String email;

  @override
  String toString() => 'LoginNotActivatedState(email: $email)';
}

class LoginErrorState extends LoginStates {
  LoginErrorState(this.error);
  final String error;

  @override
  String toString() => 'LoginErrorState(error: $error)';
}

class ResetPasswordSubmittingState extends LoginStates {
  @override
  String toString() => 'ResetPasswordSubmittingState';
}

class ResetPasswordSuccessState extends LoginStates {
  ResetPasswordSuccessState(this.message);
  final String message;

  @override
  String toString() => 'ResetPasswordSuccessState';
}

class ResetPasswordErrorState extends LoginStates {
  ResetPasswordErrorState(this.error);
  final String error;

  @override
  String toString() => 'ResetPasswordErrorState(error: $error)';
}
