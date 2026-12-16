import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/report_form_cubit.dart';
import '../../view_model/report_form_states.dart';

const _onGold = Color(0xff1A1205);

/// Gold "send" CTA; shows a spinner and ignores taps while submitting.
class ReportSendButton extends StatelessWidget {
  const ReportSendButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportFormCubit, ReportFormStates>(
      buildWhen: (previous, current) =>
          (previous is ReportFormSubmittingState) !=
          (current is ReportFormSubmittingState),
      builder: (context, state) {
        final cubit = context.read<ReportFormCubit>();
        final submitting = cubit.isSubmitting;
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.yellowColor, Color(0xffE08B1B)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: submitting
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.yellowColor.withValues(alpha: 0.40),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: submitting ? null : cubit.submit,
                child: Center(
                  child: submitting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: _onGold,
                          ),
                        )
                      : Text(
                          context.tr(LocaleKeys.send),
                          style: const TextStyle(
                            color: _onGold,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.1,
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
