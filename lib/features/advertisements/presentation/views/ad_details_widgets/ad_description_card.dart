import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// "About the product" card with the ad description.
class AdDescriptionCard extends StatelessWidget {
  const AdDescriptionCard({super.key, required this.description, this.title});

  final String description;

  /// Defaults to "about the product".
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title ?? context.tr(LocaleKeys.desAboutProduct),
            style: AppStyles.textStyle16W600Black(context),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: context.colors.text,
            ),
          ),
        ],
      ),
    );
  }
}
