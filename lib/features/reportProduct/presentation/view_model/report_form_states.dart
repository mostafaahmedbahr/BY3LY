abstract class ReportFormStates {}

class ReportFormInitialState extends ReportFormStates {
  @override
  String toString() => 'ReportFormInitialState';
}

class ReportFormReasonChangedState extends ReportFormStates {
  @override
  String toString() => 'ReportFormReasonChangedState';
}

/// Send was tapped with no reason picked; nothing was sent.
class ReportFormMissingReasonState extends ReportFormStates {
  @override
  String toString() => 'ReportFormMissingReasonState';
}

class ReportFormSubmittingState extends ReportFormStates {
  @override
  String toString() => 'ReportFormSubmittingState';
}

class ReportFormSuccessState extends ReportFormStates {
  ReportFormSuccessState(this.message);

  /// The server's message, if it sent one.
  final String? message;

  @override
  String toString() => 'ReportFormSuccessState(message: $message)';
}

class ReportFormErrorState extends ReportFormStates {
  ReportFormErrorState(this.error);
  final String error;

  @override
  String toString() => 'ReportFormErrorState(error: $error)';
}
