import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/otp_cubit.dart';
import '../../view_model/otp_states.dart';

const _radius = BorderRadius.all(Radius.circular(15));

/// Full-width gradient CTA for the confirm action, same brand as the login
/// screen, dimmed with a loader while the code is being verified.
class OtpSubmitButton extends StatelessWidget {
  const OtpSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OtpCubit, OtpStates>(
      buildWhen: (previous, current) =>
          (previous is VerifyOtpSubmittingState) !=
          (current is VerifyOtpSubmittingState),
      builder: (context, state) {
        final cubit = context.read<OtpCubit>();
        final verifying = cubit.isVerifying;
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: verifying
                    ? [
                        AppColors.mainColor.withValues(alpha: 0.55),
                        AppColors.secondColor.withValues(alpha: 0.55),
                      ]
                    : const [AppColors.mainColor, AppColors.secondColor],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: _radius,
              boxShadow: verifying
                  ? const []
                  : [
                      BoxShadow(
                        color: AppColors.mainColor.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: _radius,
              child: InkWell(
                borderRadius: _radius,
                onTap: verifying ? null : cubit.submit,
                child: Center(
                  child: verifying
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          context.tr(LocaleKeys.confirm),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
