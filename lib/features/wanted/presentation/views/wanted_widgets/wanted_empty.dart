import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shown when there are no requests to list.
class WantedEmpty extends StatelessWidget {
  const WantedEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.manage_search_rounded,
            size: 64,
            color: context.colors.border,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(LocaleKeys.noWanted),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: context.colors.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(LocaleKeys.wantedHint),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
