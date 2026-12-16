import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import 'otp_widgets/otp_listener.dart';
import 'otp_widgets/otp_view_body.dart';

/// Account activation screen. Expects an [OtpCubit] above it.
///
/// Matches the login / register screens: a zero-height `secondColor` bar
/// above the branded hero, which carries the back arrow itself.
class OtpView extends StatelessWidget {
  const OtpView({super.key});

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
      body: const OtpListener(child: OtpViewBody()),
    );
  }
}
