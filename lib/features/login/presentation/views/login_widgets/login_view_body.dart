import 'package:by3ly/core/shared_widgets/custom_global_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../view_model/login_cubit.dart';
import '../../view_model/login_states.dart';
import 'forgot_password_button.dart';
import 'login_form.dart';
import 'login_secondary_actions.dart';
import 'login_submit_button.dart';
import 'login_terms.dart';
import 'login_welcome_text.dart';

/// Wave hero on top, then the welcome copy, the form and the CTAs.
class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      children: [
        const CustomGlobalAppbarWidget(),
        Form(
          key: context.read<LoginCubit>().formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 12.r),
            child: Column(
              children: [
                const LoginWelcomeText(),
                Gap(22.h),
                const _LockWhileSubmitting(child: LoginForm()),
                Gap(6.h),
                const ForgotPasswordButton(),
                Gap(18.h),
                const LoginSubmitButton(),
                const SizedBox(height: 12),
                const _LockWhileSubmitting(child: LoginSecondaryActions()),
                Gap(10.h),
                const LoginTerms(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Blocks taps on [child] while a sign-in request is in flight.
class _LockWhileSubmitting extends StatelessWidget {
  const _LockWhileSubmitting({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginStates>(
      buildWhen: (previous, current) =>
          (previous is LoginSubmittingState) !=
          (current is LoginSubmittingState),
      builder: (context, state) =>
          IgnorePointer(ignoring: state is LoginSubmittingState, child: child),
    );
  }
}
