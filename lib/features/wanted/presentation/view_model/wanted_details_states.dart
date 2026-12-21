sealed class WantedDetailsStates {
  const WantedDetailsStates();
}

final class WantedDetailsLoading extends WantedDetailsStates {
  const WantedDetailsLoading();

  @override
  String toString() => 'WantedDetailsLoading';
}

final class WantedDetailsError extends WantedDetailsStates {
  const WantedDetailsError(this.message);
  final String message;

  @override
  String toString() => 'WantedDetailsError(message: $message)';
}

final class WantedDetailsSuccess extends WantedDetailsStates {
  const WantedDetailsSuccess();

  @override
  String toString() => 'WantedDetailsSuccess';
}

final class DeleteWantedLoading extends WantedDetailsStates {
  const DeleteWantedLoading();

  @override
  String toString() => 'DeleteWantedLoading';
}

final class DeleteWantedSuccess extends WantedDetailsStates {
  const DeleteWantedSuccess(this.message);
  final String? message;

  @override
  String toString() => 'DeleteWantedSuccess(message: $message)';
}

/// The request stays on screen; only a toast shows the error.
final class DeleteWantedError extends WantedDetailsStates {
  const DeleteWantedError(this.message);
  final String message;

  @override
  String toString() => 'DeleteWantedError(message: $message)';
}
