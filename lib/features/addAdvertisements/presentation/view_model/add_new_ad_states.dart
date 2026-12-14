abstract class AddNewAdStates {}

class AddNewAdInitialState extends AddNewAdStates {
  @override
  String toString() => 'AddNewAdInitialState';
}

/// A field, a selection or the images changed: rebuild the form.
class AddNewAdFormChangedState extends AddNewAdStates {
  @override
  String toString() => 'AddNewAdFormChangedState';
}

class AddNewAdSubmittingState extends AddNewAdStates {
  @override
  String toString() => 'AddNewAdSubmittingState';
}

class AddNewAdSuccessState extends AddNewAdStates {
  AddNewAdSuccessState(this.message);
  final String? message;

  @override
  String toString() => 'AddNewAdSuccessState(message: $message)';
}

class AddNewAdErrorState extends AddNewAdStates {
  AddNewAdErrorState(this.message);
  final String message;

  @override
  String toString() => 'AddNewAdErrorState(message: $message)';
}

/// The server rejected the publish because payment fields were missing
/// (package / free ads ran out), so the payment step must be reopened.
class AddNewAdPaymentRequiredState extends AddNewAdStates {
  AddNewAdPaymentRequiredState(this.message);
  final String message;

  @override
  String toString() => 'AddNewAdPaymentRequiredState(message: $message)';
}
