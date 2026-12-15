abstract class LegalContentStates {}

class LegalContentInitial extends LegalContentStates {}

class LegalContentLoading extends LegalContentStates {}

class LegalContentSuccess extends LegalContentStates {}

class LegalContentError extends LegalContentStates {
  LegalContentError(this.error);

  final String error;

  @override
  String toString() => 'LegalContentError(error: $error)';
}
