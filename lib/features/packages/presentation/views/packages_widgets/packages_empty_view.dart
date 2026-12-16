import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shown when the selected duration tab has no packages.
class PackagesEmptyView extends StatelessWidget {
  const PackagesEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.card_membership_outlined,
            size: 64,
            color: context.colors.border,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(LocaleKeys.noPackagesForThisDuration),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: context.colors.text,
            ),
          ),
        ],
      ),
    );
  }
}
