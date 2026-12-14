import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/register_cubit.dart';
import '../../view_model/register_states.dart';

/// Toasts the submit outcome; a successful sign-up opens the OTP screen.
class RegisterListener extends StatelessWidget {
  const RegisterListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterStates>(
      listener: (context, state) {
        switch (state) {
          case RegisterSuccessState(:final email, :final message, :final otp):
            final text = message ?? '';
            Toast.showSuccessToast(
              duration: const Duration(seconds: 10),
              msg: otp != null && otp.isNotEmpty ? '$text\nOTP : $otp' : text,
              context: context,
            );
            // Close the keyboard before navigating so the focus manager
            // doesn't highlight widgets that are about to deactivate.
            FocusScope.of(context).unfocus();
            context.pushNamed(Routes.otpView, arguments: email);
          case RegisterErrorState(:final error):
            Toast.showErrorToast(msg: error, context: context);
          default:
            break;
        }
      },
      child: child,
    );
  }
}
