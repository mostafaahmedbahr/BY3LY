import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../view_model/otp_cubit.dart';
import '../../view_model/otp_states.dart';

/// Six boxed digits, always laid out left to right. Locked while the code
/// is being verified.
class OtpPinField extends StatelessWidget {
  const OtpPinField({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OtpCubit>();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: BlocBuilder<OtpCubit, OtpStates>(
          buildWhen: (previous, current) =>
              (previous is VerifyOtpSubmittingState) !=
              (current is VerifyOtpSubmittingState),
          builder: (context, state) => PinCodeTextField(
            appContext: context,
            length: OtpCubit.codeLength,
            enabled: state is! VerifyOtpSubmittingState,
            keyboardType: TextInputType.number,
            animationType: AnimationType.fade,
            animationDuration: const Duration(milliseconds: 240),
            enableActiveFill: true,
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(16),
              fieldHeight: 56.h,
              fieldWidth: 46.w,
              activeColor: AppColors.mainColor,
              selectedColor: AppColors.mainColor,
              selectedFillColor: AppColors.mainColor.withValues(alpha: 0.12),
              activeFillColor: context.colors.surface,
              inactiveFillColor: context.colors.surface,
              inactiveColor: context.colors.border,
              disabledColor: context.colors.border,
              errorBorderColor: AppColors.redColor,
            ),
            controller: cubit.pinController,
            errorAnimationController: cubit.pinErrorController,
            // The cubit owns the controller: don't let the package dispose
            // it on unmount (double-dispose otherwise).
            autoDisposeControllers: false,
            beforeTextPaste: (_) => true,
            onChanged: (_) {},
          ),
        ),
      ),
    );
  }
}
