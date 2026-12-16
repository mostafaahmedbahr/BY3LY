import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/report_form_cubit.dart';

/// "Notes" label and the free-text description of the report.
class ReportNotesField extends StatelessWidget {
  const ReportNotesField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.notes),
          style: AppStyles.textStyle16W600Black(context),
        ),
        const CustomSizedBox(height: 12),
        CustomTextFormField(
          keyboardType: TextInputType.multiline,
          maxLines: 5,
          hintText: context.tr(LocaleKeys.writeReasonForReport),
          controller: context.read<ReportFormCubit>().notesController,
        ),
      ],
    );
  }
}
