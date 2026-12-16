import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/report_form_cubit.dart';
import '../../view_model/report_form_states.dart';
import '../../view_model/report_reason.dart';

/// Toasts the submit outcome. A sent ad report closes the screen; a sent
/// complaint stays with an empty form.
class ReportFormListener extends StatelessWidget {
  const ReportFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReportFormCubit, ReportFormStates>(
      listener: (context, state) {
        switch (state) {
          case ReportFormSuccessState(:final message):
            final text = message?.trim() ?? '';
            Toast.showSuccessToast(
              msg: text.isNotEmpty ? text : context.tr(LocaleKeys.reportSent),
              context: context,
            );
            if (context.read<ReportFormCubit>().flow == ReportFlow.ad) {
              Navigator.maybePop(context, true);
            }
          case ReportFormMissingReasonState():
            Toast.showErrorToast(
              msg: context.tr(LocaleKeys.pleaseSelectReason),
              context: context,
            );
          case ReportFormErrorState(:final error):
            Toast.showErrorToast(msg: error, context: context);
          default:
            break;
        }
      },
      child: child,
    );
  }
}
