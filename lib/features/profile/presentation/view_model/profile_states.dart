import '../../data/models/profile_data_model.dart';

abstract class ProfileStates {}

/// Nothing loaded yet, or the profile was cleared.
class ProfileInitialState extends ProfileStates {
  @override
  String toString() => 'ProfileInitialState';
}

class ProfileLoadingState extends ProfileStates {
  @override
  String toString() => 'ProfileLoadingState';
}

class ProfileLoadedState extends ProfileStates {
  ProfileLoadedState(this.profile);
  final ProfileModel profile;

  @override
  String toString() => 'ProfileLoadedState(userId: ${profile.data?.user?.id})';
}

/// The fetch failed. A profile loaded earlier is kept.
class ProfileErrorState extends ProfileStates {
  ProfileErrorState(this.error);
  final String error;

  @override
  String toString() => 'ProfileErrorState(error: $error)';
}

class ProfileLoggingOutState extends ProfileStates {
  @override
  String toString() => 'ProfileLoggingOutState';
}

/// The local session is cleared, whatever the server answered.
class ProfileLoggedOutState extends ProfileStates {
  ProfileLoggedOutState({this.message, this.serverError});

  /// The server's message when it confirmed the logout.
  final String? message;

  /// Why the server logout failed (offline, 5xx, …), if it did.
  final String? serverError;

  bool get confirmedByServer => serverError == null;

  @override
  String toString() =>
      'ProfileLoggedOutState(message: $message, serverError: $serverError)';
}
