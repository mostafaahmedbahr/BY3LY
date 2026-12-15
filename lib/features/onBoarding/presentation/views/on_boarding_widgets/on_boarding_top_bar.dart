import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Brand mark + app name, with a skip action. Pass a null [onSkip] to hide
/// the skip action (on the last slide).
class OnBoardingTopBar extends StatelessWidget {
  const OnBoardingTopBar({super.key, required this.onSkip});

  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.yellowColor.withValues(alpha: 0.9),
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: AppColors.yellowColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            context.tr(LocaleKeys.appName),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          if (onSkip != null)
            InkWell(
              onTap: onSkip,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  context.tr(LocaleKeys.skip),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
