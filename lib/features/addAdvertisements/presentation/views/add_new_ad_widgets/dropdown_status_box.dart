import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Stands in for a dropdown while its list loads or failed, at the same
/// height so the layout doesn't jump.
class DropdownStatusBox extends StatelessWidget {
  const DropdownStatusBox({super.key, required this.child});

  /// A spinner with [label]: the list is still loading.
  DropdownStatusBox.loading(String label, {Key? key})
    : this(
        key: key,
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      );

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );
  }
}

/// Small centered spinner for a dropdown whose items are loading.
class DropdownSpinner extends StatelessWidget {
  const DropdownSpinner({super.key});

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
