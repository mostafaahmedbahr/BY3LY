import 'package:by3ly/core/shared_widgets/custom_button.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// "Apply (n)" button at the bottom of the filter sheet.
class FilterApplyButton extends StatelessWidget {
  const FilterApplyButton({
    super.key,
    required this.activeCount,
    required this.onPressed,
  });

  final int activeCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final apply = context.tr(LocaleKeys.apply);
    return CustomButton(
      btnText: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            activeCount == 0 ? apply : '$apply ($activeCount)',
            style: AppStyles.textStyle14W500White.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
      onPressed: onPressed,
    );
  }
}
