import 'package:by3ly/core/app_services/local_services/local_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/delete_account_model.dart';
import '../../data/repos/delete_account_repos.dart';
import 'delete_account_states.dart';

class DeleteAccountCubit extends Cubit<DeleteAccountStates> {
  DeleteAccountCubit(this.deleteAccountRepos) : super(DeleteAccountInitState());

  static DeleteAccountCubit get(BuildContext context) =>
      BlocProvider.of<DeleteAccountCubit>(context);

  final DeleteAccountRepos deleteAccountRepos;
  DeleteAccountModel? deleteAccountModel;

  Future<void> deleteAccount() async {
    if (state is DeleteAccountLoading) return; // debounce double taps
    emit(DeleteAccountLoading());
    final result = await deleteAccountRepos.deleteAccount();
    if (isClosed) return;
    await result.fold(
      (failure) async {
        emit(DeleteAccountError(failure.errMessage));
      },
      (data) async {
        if (data.status == true) {
          deleteAccountModel = data;
          // A deleted account must never stay signed in on this device, so
          // the session is gone before the UI hears about the success.
          await LocalSession.clear();
          if (isClosed) return;
          emit(DeleteAccountSuccess(data));
        } else {
          final serverMessage = data.message?.trim();
          emit(
            DeleteAccountError(
              (serverMessage == null || serverMessage.isEmpty)
                  ? null
                  : serverMessage,
            ),
          );
        }
      },
    );
  }
}
