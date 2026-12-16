import 'package:by3ly/core/app_services/local_services/session_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/delete_account_repos.dart';
import 'delete_account_states.dart';

class DeleteAccountCubit extends Cubit<DeleteAccountStates> {
  DeleteAccountCubit(this._repo) : super(DeleteAccountInitState());

  final DeleteAccountRepos _repo;

  Future<void> deleteAccount() async {
    if (state is DeleteAccountLoading) return; // debounce double taps
    emit(DeleteAccountLoading());
    final result = await _repo.deleteAccount();
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(DeleteAccountError(failure.errMessage)),
      (data) async {
        if (data.status != true) {
          emit(DeleteAccountError(data.serverMessage));
          return;
        }
        // A deleted account must never stay signed in on this device, so
        // the session is gone before the UI hears about the success.
        await SessionManager.logout();
        if (isClosed) return;
        emit(DeleteAccountSuccess(data));
      },
    );
  }
}
