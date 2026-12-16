import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_services/local_services/session_manager.dart';

/// For app-wide cubits that hold data of the signed-in user.
///
/// They outlive a logout (they are provided above the navigator), so each
/// one empties itself through [onLoggedOut] when [SessionManager.logout]
/// runs, whatever path triggered it (logout button, 401, delete account...).
///
/// Call [listenForLogout] from the constructor. A request started before the
/// logout must not bring the old user's data back: capture [sessionEpoch]
/// before awaiting and drop the answer when [sessionEndedSince] is true.
mixin SessionScoped<S> on Cubit<S> {
  StreamSubscription<void>? _loggedOutSub;
  int _sessionEpoch = 0;

  /// Bumped on every logout.
  int get sessionEpoch => _sessionEpoch;

  /// True when a logout happened after [epoch] was read.
  bool sessionEndedSince(int epoch) => epoch != _sessionEpoch;

  @protected
  void listenForLogout() {
    _loggedOutSub ??= SessionManager.loggedOut.listen((_) {
      _sessionEpoch++;
      if (!isClosed) onLoggedOut();
    });
  }

  /// Drops every piece of user data and returns to the initial state.
  @protected
  void onLoggedOut();

  @override
  Future<void> close() {
    // Not awaited: cancelling a broadcast subscription is synchronous, and
    // its returned (root-zone) future never completes under fake async
    // (widget tests), which would hang `close()`.
    unawaited(_loggedOutSub?.cancel());
    _loggedOutSub = null;
    return super.close();
  }
}
