import 'dart:math' as math;

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Three small gold dots that rise and brighten in turn, shown while the
/// splash waits for the next screen.
class SplashLoadingDots extends StatelessWidget {
  const SplashLoadingDots({super.key, required this.loop});

  /// Repeats 0 → 1; the dots run two waves per cycle.
  final Animation<double> loop;

  static const int _count = 3;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: loop,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_count, (i) {
          final phase = (loop.value * 2 - i / _count) % 1.0;
          // A single smooth bump per wave, flat for the rest.
          final bump = phase < 0.5 ? math.sin(phase * 2 * math.pi) : 0.0;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Transform.translate(
              offset: Offset(0, -6 * bump),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.yellowColor.withValues(
                    alpha: 0.45 + 0.55 * bump,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
