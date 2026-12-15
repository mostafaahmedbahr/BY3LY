import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Gold gradient call to action: "Next" on every slide but the last,
/// where it becomes "Get started".
class OnBoardingCtaButton extends StatelessWidget {
  const OnBoardingCtaButton({
    super.key,
    required this.isLast,
    required this.onTap,
  });

  final bool isLast;
  final VoidCallback onTap;

  static const Color _foreground = Color(0xff1A1205);
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.yellowColor, Color(0xffE08B1B)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: AppColors.yellowColor.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: _radius,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.tr(isLast ? LocaleKeys.getStarted : LocaleKeys.next),
                  style: const TextStyle(
                    color: _foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isLast
                      ? Icons.arrow_outward_rounded
                      : Icons.arrow_forward_rounded,
                  color: _foreground,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
