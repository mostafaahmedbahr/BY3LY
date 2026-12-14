import 'dart:math' as math;

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/splash/presentation/views/widgets/splash_ripples.dart';
import 'package:flutter/material.dart';

/// Brand gradient with a breathing gold glow and expanding gold rings
/// centred behind the logo.
///
/// [loop] repeats forever (0 → 1) and drives the pulse; [reveal] fades the
/// glow and rings in once during the intro.
class SplashBackground extends StatelessWidget {
  const SplashBackground({
    super.key,
    required this.loop,
    required this.reveal,
    required this.child,
  });

  final Animation<double> loop;
  final Animation<double> reveal;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.darkMainColor,
            AppColors.mainColor,
            AppColors.secondColor,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: SizedBox.expand(
        child: Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: FadeTransition(
                opacity: reveal,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _PulsingGlow(loop: loop),
                    SplashRipples(loop: loop),
                  ],
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _PulsingGlow extends StatelessWidget {
  const _PulsingGlow({required this.loop});

  final Animation<double> loop;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: loop,
      builder: (context, _) {
        final wave = math.sin(loop.value * 2 * math.pi);
        return Transform.scale(
          scale: 1 + 0.08 * wave,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.yellowColor.withValues(alpha: 0.24 + 0.08 * wave),
                  AppColors.yellowColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
