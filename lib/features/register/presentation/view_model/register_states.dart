abstract class RegisterStates {}

class RegisterInitialState extends RegisterStates {
  @override
  String toString() => 'RegisterInitialState';
}

class RegisterPasswordVisibilityChangedState extends RegisterStates {
  @override
  String toString() => 'RegisterPasswordVisibilityChangedState';
}

class RegisterBirthDateChangedState extends RegisterStates {
  @override
  String toString() => 'RegisterBirthDateChangedState';
}

/// The profile picture was picked or removed.
class RegisterImageChangedState extends RegisterStates {
  @override
  String toString() => 'RegisterImageChangedState';
}

class RegisterSubmittingState extends RegisterStates {
  @override
  String toString() => 'RegisterSubmittingState';
}

/// The account was created; the form is already cleared.
class RegisterSuccessState extends RegisterStates {
  RegisterSuccessState({required this.email, this.message, this.otp});

  /// The email to activate on the OTP screen.
  final String email;

  /// The server's message, if it sent one.
  final String? message;

  /// The activation code, when the backend returns it.
  final String? otp;

  @override
  String toString() =>
      'RegisterSuccessState(email: $email, message: $message, '
      'hasOtp: ${otp != null})';
}

class RegisterErrorState extends RegisterStates {
  RegisterErrorState(this.error);
  final String error;

  @override
  String toString() => 'RegisterErrorState(error: $error)';
}
