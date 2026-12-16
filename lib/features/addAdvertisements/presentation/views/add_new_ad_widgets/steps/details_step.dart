import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../view_model/add_new_ad_cubit.dart';
import '../form_field_icon.dart';

/// Name and description.
class DetailsStep extends StatelessWidget {
  const DetailsStep({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddNewAdCubit>();
    return Column(
      children: [
        CustomTextFormField(
          controller: cubit.nameCon,
          keyboardType: TextInputType.text,
          labelText: context.tr(LocaleKeys.adName),
          onChanged: (_) => cubit.notifyFormChanged(),
          prefixIcon: const FormFieldIcon(Icons.title_rounded),
        ),
        const SizedBox(height: 12),
        CustomTextFormField(
          controller: cubit.descCon,
          keyboardType: TextInputType.multiline,
          maxLines: 5,
          labelText: context.tr(LocaleKeys.adDescription),
          onChanged: (_) => cubit.notifyFormChanged(),
          prefixIcon: const FormFieldIcon(Icons.description_outlined),
        ),
      ],
    );
  }
}
