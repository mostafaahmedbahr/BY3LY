import '../../data/models/delete_account_model.dart';

// States are not `const` on purpose: a const instance is identical to the
// previous one, and Cubit.emit drops a state equal to the current state.
sealed class DeleteAccountStates {}

final class DeleteAccountInitState extends DeleteAccountStates {}

final class DeleteAccountLoading extends DeleteAccountStates {}

final class DeleteAccountSuccess extends DeleteAccountStates {
  DeleteAccountSuccess(this.deleteAccountModel);
  final DeleteAccountModel deleteAccountModel;
}

final class DeleteAccountError extends DeleteAccountStates {
  DeleteAccountError(this.message);

  /// Null when the server rejected the deletion without a message —
  /// the view substitutes a localized fallback.
  final String? message;
}
