import 'package:by3ly/core/shared_widgets/custom_global_app_bar.dart';
import 'package:flutter/material.dart';

import 'otp_header.dart';
import 'otp_pin_field.dart';
import 'otp_resend_button.dart';
import 'otp_submit_button.dart';

/// Wave hero on top, then the header, the code field, the resend footer and
/// the confirm CTA.
class OtpViewBody extends StatelessWidget {
  const OtpViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: const [
        CustomGlobalAppbarWidget(arrowBackOrNot: true),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 22, 24, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OtpHeader(),
              SizedBox(height: 6),
              OtpPinField(),
              OtpResendButton(),
              SizedBox(height: 18),
              OtpSubmitButton(),
            ],
          ),
        ),
      ],
    );
  }
}
