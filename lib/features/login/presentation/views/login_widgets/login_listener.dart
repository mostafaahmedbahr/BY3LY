import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/login_cubit.dart';
import '../../view_model/login_states.dart';

/// Reacts to the sign-in outcome: an activated account opens the home
/// layout, one that isn't activated yet opens the OTP screen.
class LoginListener extends StatelessWidget {
  const LoginListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginStates>(
      listenWhen: (previous, current) =>
          current is LoginSuccessState ||
          current is LoginNotActivatedState ||
          current is LoginErrorState,
      listener: (context, state) {
        switch (state) {
          case LoginSuccessState(:final token, :final message):
            _onSignedIn(context, token);
            Toast.showSuccessToast(
              msg: message?.trim().isNotEmpty == true
                  ? message!
                  : context.tr(LocaleKeys.loginSuccess),
              context: context,
            );
          case LoginNotActivatedState(:final email):
            FocusScope.of(context).unfocus();
            context.pushNamed(Routes.otpView, arguments: email);
            Toast.showSuccessToast(
              duration: const Duration(seconds: 10),
              msg: context.tr(
                LocaleKeys.theActivationCodeHasBeenSentToYourEmailAddress,
              ),
              context: context,
            );
          case LoginErrorState(:final error):
            Toast.showErrorToast(msg: error, context: context);
          default:
            break;
        }
      },
      child: child,
    );
  }

  void _onSignedIn(BuildContext context, String token) {
    // A real login ends any previous guest mode.
    context.read<AuthCubit>().loginWithToken(token);
    // Fetch the fresh profile right away (drops any previous user's data).
    try {
      context.read<ProfileCubit>().getProfile();
    } catch (_) {
      // No ProfileCubit above this screen (e.g. in tests): the layout
      // loads the profile itself.
    }
    // Close the keyboard before navigating so the focus manager doesn't
    // highlight widgets that are about to deactivate.
    FocusScope.of(context).unfocus();
    context.pushNamedAndRemoveAll(Routes.layoutView);
  }
}
