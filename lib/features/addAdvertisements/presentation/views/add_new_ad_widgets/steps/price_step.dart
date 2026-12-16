import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../view_model/add_new_ad_cubit.dart';
import '../../../view_model/add_new_ad_states.dart';
import '../form_field_icon.dart';
import '../switch_row.dart';

/// Price, discount, and the negotiable / urgent switches.
class PriceStep extends StatelessWidget {
  const PriceStep({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddNewAdCubit, AddNewAdStates>(
      builder: (context, _) {
        final cubit = context.read<AddNewAdCubit>();
        final percentage = cubit.discountPercentage;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    controller: cubit.priceCon,
                    keyboardType: TextInputType.number,
                    labelText: context.tr(LocaleKeys.adPrice),
                    prefixIcon: const FormFieldIcon(Icons.payments_outlined),
                    suffixIcon: percentage == null
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              '-${percentage.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: AppColors.redColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                    onChanged: (_) => cubit.notifyFormChanged(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomTextFormField(
                    controller: cubit.discountCon,
                    keyboardType: TextInputType.number,
                    labelText: context.tr(LocaleKeys.discount),
                    prefixIcon: const FormFieldIcon(Icons.attach_money),
                    onChanged: (_) => cubit.notifyFormChanged(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchRow(
              title: context.tr(LocaleKeys.negotiable),
              icon: Icons.handshake_outlined,
              value: cubit.isNegotiable,
              onChanged: cubit.toggleNegotiable,
            ),
            const SizedBox(height: 8),
            SwitchRow(
              title: context.tr(LocaleKeys.urgent),
              icon: Icons.bolt_outlined,
              value: cubit.isUrgent,
              onChanged: cubit.toggleUrgent,
            ),
          ],
        );
      },
    );
  }
}
