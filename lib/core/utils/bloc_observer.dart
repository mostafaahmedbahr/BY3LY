import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'log_redactor.dart';

/// Logs only type information for events/transitions/states.
///
/// Auth states hold `LoginModel`/`OtpModel` instances carrying `user.token`;
/// their `toString()` (or a future override) can expose credentials, so full
/// state objects must never be interpolated into a log.
class SimpleBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    logWarning('${bloc.runtimeType} event: ${event?.runtimeType}');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    logWarning(
      '${bloc.runtimeType} state: ${change.currentState.runtimeType} -> '
      '${change.nextState.runtimeType}',
    );
  }

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    logWarning('Created ${bloc.runtimeType}');
  }

  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    logWarning(
      '${bloc.runtimeType} transition: '
      '${transition.event.runtimeType} / '
      '${transition.currentState.runtimeType} -> '
      '${transition.nextState.runtimeType}',
    );
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    logError('${bloc.runtimeType} error: ${redact(error.toString())}');
    super.onError(bloc, error, stackTrace);
  }
}
