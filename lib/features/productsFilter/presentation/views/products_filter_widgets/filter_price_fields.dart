import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// "From – To" price inputs.
class FilterPriceFields extends StatelessWidget {
  const FilterPriceFields({
    super.key,
    required this.minController,
    required this.maxController,
    required this.onChanged,
  });

  final TextEditingController minController;
  final TextEditingController maxController;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomTextFormField(
            controller: minController,
            keyboardType: TextInputType.number,
            labelText: context.tr(LocaleKeys.priceFrom),
            onChanged: (_) => onChanged(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Container(
            height: 2,
            width: 14,
            decoration: BoxDecoration(
              color: context.colors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Expanded(
          child: CustomTextFormField(
            controller: maxController,
            keyboardType: TextInputType.number,
            labelText: context.tr(LocaleKeys.to),
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }
}
