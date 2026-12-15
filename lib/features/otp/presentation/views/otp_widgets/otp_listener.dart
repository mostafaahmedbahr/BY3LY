import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/otp_cubit.dart';
import '../../view_model/otp_states.dart';

/// Reacts to the verify / resend outcomes: a verified account is signed in
/// and sent to pick its location; every other outcome shows a toast.
class OtpListener extends StatelessWidget {
  const OtpListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OtpCubit, OtpStates>(
      listenWhen: (previous, current) =>
          current is VerifyOtpSuccessState ||
          current is VerifyOtpErrorState ||
          current is ResendOtpSuccessState ||
          current is ResendOtpErrorState,
      listener: (context, state) {
        switch (state) {
          case VerifyOtpSuccessState(:final token, :final message):
            Toast.showSuccessToast(
              msg: message?.trim().isNotEmpty == true
                  ? message!
                  : context.tr(LocaleKeys.loginSuccess),
              context: context,
            );
            _onVerified(context, token);
          case VerifyOtpErrorState(:final error):
            Toast.showErrorToast(msg: error, context: context);
          case ResendOtpSuccessState(:final message):
            Toast.showSuccessToast(
              msg: message,
              context: context,
              duration: const Duration(seconds: 8),
            );
          case ResendOtpErrorState(:final error):
            Toast.showErrorToast(msg: error, context: context);
          default:
            break;
        }
      },
      child: child,
    );
  }

  void _onVerified(BuildContext context, String token) {
    // Sign the app in so the splash / guard logic treats the user as
    // logged-in.
    if (token.isNotEmpty) {
      context.read<AuthCubit>().loginWithToken(token);
    }
    // Fetch the fresh profile right after activation.
    try {
      context.read<ProfileCubit>().getProfile();
    } catch (_) {
      // No ProfileCubit above this screen (e.g. in tests): the layout
      // loads the profile itself.
    }
    // Close the keyboard before navigating so the focus manager doesn't
    // highlight widgets that are about to deactivate.
    FocusScope.of(context).unfocus();
    context.pushNamedAndRemoveAll(Routes.chooseLocationView);
  }
}
