import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/delete_account_cubit.dart';
import '../../view_model/delete_account_states.dart';
import 'delete_account_cta.dart';

/// Asks for an explicit confirmation first (destructive, irreversible after
/// 90 days), shows a spinner while the request is in flight, then clears the
/// loaded profile and auth state and routes to the login screen.
class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({super.key});

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.tr(LocaleKeys.deleteAccount),
      message: context.tr(LocaleKeys.deleteAccountConfirmMessage),
      confirmText: context.tr(LocaleKeys.deleteNow),
      icon: Icons.delete_forever_rounded,
    );
    if (confirmed && context.mounted) {
      context.read<DeleteAccountCubit>().deleteAccount();
    }
  }

  void _onState(BuildContext context, DeleteAccountStates state) {
    switch (state) {
      case DeleteAccountSuccess(:final deleteAccountModel):
        // The cubit already cleared the stored session; drop the
        // in-memory user and auth state too.
        context.read<ProfileCubit?>()?.clearProfile();
        context.read<AuthCubit?>()?.logout();
        LayoutCubit.pageIndex = 0;
        Toast.showSuccessToast(
          context: context,
          msg:
              deleteAccountModel.serverMessage ??
              context.tr(LocaleKeys.deleteAccount),
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.loginView,
          (route) => false,
        );
      case DeleteAccountError(:final message):
        Toast.showErrorToast(
          context: context,
          msg: message ?? context.tr(LocaleKeys.deleteAccountFailed),
        );
      case DeleteAccountInitState() || DeleteAccountLoading():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeleteAccountCubit, DeleteAccountStates>(
      listener: _onState,
      builder: (context, state) {
        final submitting = state is DeleteAccountLoading;
        return DeleteAccountCta(
          submitting: submitting,
          onTap: submitting ? null : () => _confirmAndDelete(context),
        );
      },
    );
  }
}
