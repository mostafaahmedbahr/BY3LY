import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/register_cubit.dart';
import '../../view_model/register_states.dart';

const _radius = BorderRadius.all(Radius.circular(14));

/// Primary CTA — same look as the login button (gradient main → second
/// color, glow shadow, full width). Shows a loader while submitting.
class RegisterSubmitButton extends StatelessWidget {
  const RegisterSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterStates>(
      buildWhen: (previous, current) =>
          (previous is RegisterSubmittingState) !=
          (current is RegisterSubmittingState),
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();
        if (cubit.isSubmitting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: CustomLoading(),
          );
        }
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.mainColor, AppColors.secondColor],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: _radius,
              boxShadow: [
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
                onTap: cubit.submit,
                child: Center(
                  child: Text(
                    context.tr(LocaleKeys.register2),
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
