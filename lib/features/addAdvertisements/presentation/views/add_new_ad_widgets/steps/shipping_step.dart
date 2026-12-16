import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../view_model/add_new_ad_cubit.dart';
import '../../../view_model/add_new_ad_states.dart';
import '../chips_row.dart';

/// Shipping type and item condition.
class ShippingStep extends StatelessWidget {
  const ShippingStep({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddNewAdCubit, AddNewAdStates>(
      builder: (context, _) {
        final cubit = context.read<AddNewAdCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChipsRow(
              options: [
                ChipOption(
                  value: 'free',
                  label: context.tr(LocaleKeys.freeShipping),
                ),
                ChipOption(
                  value: 'paid',
                  label: context.tr(LocaleKeys.paidShipping),
                ),
              ],
              selected: cubit.shippingType,
              onSelected: cubit.selectShipping,
            ),
            const SizedBox(height: 16),
            Text(
              context.tr(LocaleKeys.condition),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.text,
              ),
            ),
            const SizedBox(height: 8),
            ChipsRow(
              options: [
                ChipOption(
                  value: 'new',
                  label: context.tr(LocaleKeys.conditionNew),
                ),
                ChipOption(
                  value: 'used',
                  label: context.tr(LocaleKeys.conditionUsed),
                ),
              ],
              selected: cubit.condition,
              onSelected: cubit.selectCondition,
            ),
          ],
        );
      },
    );
  }
}
