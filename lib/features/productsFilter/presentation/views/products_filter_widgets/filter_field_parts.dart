import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Decoration shared by the filter sheet's dropdowns.
InputDecoration filterFieldDecoration(
  BuildContext context,
  String label,
  IconData icon,
) {
  final noBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );
  return InputDecoration(
    fillColor: context.colors.surfaceVariant,
    filled: true,
    prefixIcon: Icon(icon, color: AppColors.mainColor, size: 20),
    labelText: label,
    labelStyle: TextStyle(color: context.colors.accent, fontSize: 12),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    border: noBorder,
    enabledBorder: noBorder,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.mainColor, width: 1.2),
    ),
  );
}

/// Small spinner shown while a dropdown's options load.
class FilterFieldLoader extends StatelessWidget {
  const FilterFieldLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

/// A dropdown's options failed to load: the error and a retry button.
class FilterLoadError extends StatelessWidget {
  const FilterLoadError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: TextStyle(color: context.colors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(context.tr(LocaleKeys.retry)),
        ),
      ],
    );
  }
}

/// Placeholder when a dropdown has nothing to offer.
class FilterNoOptions extends StatelessWidget {
  const FilterNoOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('-', style: TextStyle(color: context.colors.textSecondary));
  }
}
