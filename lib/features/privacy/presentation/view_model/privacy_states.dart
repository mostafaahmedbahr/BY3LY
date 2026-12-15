abstract class PrivacyStates {}

class PrivacyInitialState extends PrivacyStates {
  @override
  String toString() => 'PrivacyInitialState';
}

/// The selected contact method changed; read it from the cubit.
class PrivacyContactMethodChangedState extends PrivacyStates {
  @override
  String toString() => 'PrivacyContactMethodChangedState';
}

/// The new-products notification flag changed; read it from the cubit.
class PrivacyNotifyNewProductsChangedState extends PrivacyStates {
  @override
  String toString() => 'PrivacyNotifyNewProductsChangedState';
}

class GetSettingsLoadingState extends PrivacyStates {
  @override
  String toString() => 'GetSettingsLoadingState';
}

/// The settings are loaded; read them from the cubit.
class GetSettingsSuccessState extends PrivacyStates {
  @override
  String toString() => 'GetSettingsSuccessState';
}

class GetSettingsErrorState extends PrivacyStates {
  GetSettingsErrorState(this.error);
  final String error;

  @override
  String toString() => 'GetSettingsErrorState(error: $error)';
}

class UpdateSettingsLoadingState extends PrivacyStates {
  @override
  String toString() => 'UpdateSettingsLoadingState';
}

/// The settings were saved. [message] is the server's, possibly null.
class UpdateSettingsSuccessState extends PrivacyStates {
  UpdateSettingsSuccessState([this.message]);
  final String? message;

  @override
  String toString() => 'UpdateSettingsSuccessState(message: $message)';
}

class UpdateSettingsErrorState extends PrivacyStates {
  UpdateSettingsErrorState(this.error);
  final String error;

  @override
  String toString() => 'UpdateSettingsErrorState(error: $error)';
}
