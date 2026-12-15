import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Green gradient band with a gift badge and the animated free-ads count.
class FreeAdsWelcomeHeader extends StatelessWidget {
  const FreeAdsWelcomeHeader({
    super.key,
    required this.counter,
    required this.count,
  });

  /// Drives the count-up from 0 to [count].
  final Animation<double> counter;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.mainColor, AppColors.secondColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Soft decorative circles in the background.
          PositionedDirectional(
            top: -40,
            start: -30,
            child: _Bubble(size: 110, opacity: 0.08),
          ),
          PositionedDirectional(
            bottom: -50,
            end: -20,
            child: _Bubble(size: 130, opacity: 0.07),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.yellowColor,
                  size: 30,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: counter,
                builder: (_, _) {
                  final value =
                      (count * Curves.easeOutCubic.transform(counter.value))
                          .round();
                  return Text(
                    '$value',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Text(
                context.tr(LocaleKeys.freeAdsWelcomeCountLabel),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}
