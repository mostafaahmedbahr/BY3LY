import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import 'login_widgets/login_listener.dart';
import 'login_widgets/login_view_body.dart';

/// Sign-in screen. Expects a [LoginCubit] above it.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.secondColor,
        elevation: 0,
        toolbarHeight: 0,
        scrolledUnderElevation: 0,
      ),
      body: const LoginListener(child: LoginViewBody()),
    );
  }
}
