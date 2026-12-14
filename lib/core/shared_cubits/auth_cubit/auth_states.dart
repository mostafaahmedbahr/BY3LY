/// Session states. They carry no data, so each is a const singleton and
/// [AuthCubit] never re-emits the state it is already in.
abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthGuestState extends AuthState {
  const AuthGuestState();
}

class AuthLoggedInState extends AuthState {
  const AuthLoggedInState();
}

class AuthLoggedOutState extends AuthState {
  const AuthLoggedOutState();
}
