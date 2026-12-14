import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/profile_cubit.dart';
import '../../view_model/profile_states.dart';

void showLogoutDialog(BuildContext context) {
  showCupertinoDialog<void>(
    context: context,
    builder: (_) => const LogoutDialog(),
  );
}

/// Asks to confirm the logout, runs it, then opens the login screen.
class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileStates>(
      listenWhen: (_, current) => current is ProfileLoggedOutState,
      listener: (context, state) =>
          _onLoggedOut(context, state as ProfileLoggedOutState),
      buildWhen: (previous, current) =>
          (previous is ProfileLoggingOutState) !=
          (current is ProfileLoggingOutState),
      builder: (context, state) {
        final loggingOut = state is ProfileLoggingOutState;
        return CupertinoAlertDialog(
          title: Text(context.tr(LocaleKeys.confirmLogout)),
          content: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(context.tr(LocaleKeys.areYouSureLogout)),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: loggingOut ? null : () => Navigator.pop(context),
              child: Text(context.tr(LocaleKeys.cancel)),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: loggingOut ? null : ProfileCubit.get(context).logout,
              child: loggingOut
                  ? const SizedBox(
                      height: 30,
                      width: 30,
                      child: CustomLoading(),
                    )
                  : Text(
                      context.tr(LocaleKeys.logout),
                      style: const TextStyle(color: AppColors.redColor),
                    ),
            ),
          ],
        );
      },
    );
  }

  /// The cubit cleared the local session on both outcomes, so the app always
  /// goes back to login; only the toast differs.
  void _onLoggedOut(BuildContext context, ProfileLoggedOutState state) {
    context.read<AuthCubit?>()?.logout();
    if (state.confirmedByServer) {
      final message = state.message;
      if (message != null && message.isNotEmpty) {
        Toast.showSuccessToast(msg: message, context: context);
      }
    } else {
      // Logged out locally; the server may revoke the token on expiry.
      Toast.showErrorToast(
        msg: context.tr(LocaleKeys.youLoggedOutPleaseLoginAgain),
        context: context,
      );
    }
    LayoutCubit.pageIndex = 0;
    context.pushNamedAndRemoveAll(Routes.loginView);
  }
}
