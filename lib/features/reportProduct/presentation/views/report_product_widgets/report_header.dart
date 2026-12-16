import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/report_form_cubit.dart';
import '../../view_model/report_reason.dart';

/// "Reason for report" title and a hint that depends on the flow.
class ReportHeader extends StatelessWidget {
  const ReportHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isAd = context.read<ReportFormCubit>().flow == ReportFlow.ad;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.reasonForReport),
          style: AppStyles.textStyle16W600Black(context).copyWith(fontSize: 20),
        ),
        const CustomSizedBox(height: 10),
        Text(
          context.tr(
            isAd ? LocaleKeys.selectReason : LocaleKeys.tellUsWhatHappened,
          ),
          style: AppStyles.textStyle12W600Gary(context),
        ),
      ],
    );
  }
}
