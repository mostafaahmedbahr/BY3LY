import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Small white circle with a red close icon that takes a product out of
/// the comparison. Same visual language as `MinimalHeart`.
class RemoveFromCompareButton extends StatelessWidget {
  const RemoveFromCompareButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface,
      shape: CircleBorder(side: BorderSide(color: context.colors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        child: const SizedBox.square(
          dimension: 32,
          child: Icon(Icons.close_rounded, size: 16, color: AppColors.redColor),
        ),
      ),
    );
  }
}
