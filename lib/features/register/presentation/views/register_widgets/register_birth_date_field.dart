import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/birth_date.dart';
import '../../view_model/register_cubit.dart';

/// Read-only field that opens a date picker; the age sent to the API is
/// computed from the picked date. Dates under [minRegisterAge] can't be picked.
class RegisterBirthDateField extends StatelessWidget {
  const RegisterBirthDateField({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RegisterCubit>();
    return CustomTextFormField(
      controller: cubit.birthDateController,
      readOnly: true,
      onTap: () => _pick(context, cubit),
      validator: (_) => cubit.birthDate == null
          ? context.tr(LocaleKeys.birthDateRequired)
          : null,
      hintText: context.tr(LocaleKeys.birthDate),
      prefixIcon: Icon(
        Icons.calendar_month_outlined,
        color: context.colors.textSecondary,
      ),
    );
  }

  Future<void> _pick(BuildContext context, RegisterCubit cubit) async {
    FocusScope.of(context).unfocus();
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.birthDate ?? DateTime(today.year - 25),
      firstDate: DateTime(today.year - 100),
      lastDate: latestAllowedBirthDate(today),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.year,
      helpText: context.tr(LocaleKeys.birthDate),
    );
    if (picked == null || !context.mounted) return;
    final age = ageOn(picked, today).toString();
    cubit.setBirthDate(
      picked,
      label:
          '${formatBirthDate(picked)}  '
          '(${context.tr(LocaleKeys.yearsOld, args: [age])})',
    );
  }
}
