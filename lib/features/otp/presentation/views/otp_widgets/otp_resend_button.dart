import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/otp_cubit.dart';
import '../../view_model/otp_states.dart';

/// Resend footer: a dim countdown while the cooldown runs, then a "resend
/// code" button (a loader while that request is in flight).
class OtpResendButton extends StatelessWidget {
  const OtpResendButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OtpCubit>();
    return Center(
      child: BlocBuilder<OtpCubit, OtpStates>(
        buildWhen: (previous, current) =>
            (previous is ResendOtpSubmittingState) !=
            (current is ResendOtpSubmittingState),
        builder: (context, state) {
          if (state is ResendOtpSubmittingState) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: SizedBox(
                height: 34,
                width: 34,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            );
          }
          return ValueListenableBuilder<int>(
            valueListenable: cubit.resendCountdown,
            builder: (context, seconds, _) => seconds > 0
                ? _Countdown(seconds: seconds)
                : TextButton.icon(
                    onPressed: cubit.resendOtp,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: AppColors.mainColor,
                    ),
                    label: Text(
                      context.tr(LocaleKeys.resendCode),
                      style: const TextStyle(
                        color: AppColors.mainColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.textSecondary.withValues(alpha: 0.85);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.timer_outlined, size: 15, color: color),
        const SizedBox(width: 6),
        Text(
          context
              .tr(LocaleKeys.resendCodeIn)
              .replaceAll('{seconds}', '$seconds'),
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
