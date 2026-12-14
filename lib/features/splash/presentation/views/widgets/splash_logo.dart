import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:flutter/material.dart';

/// The transparent بيعلي wordmark with a light sweep across it, and a gold
/// hairline flourish that grows out from the centre beneath it.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, required this.shimmer, required this.flourish});

  final Animation<double> shimmer;
  final Animation<double> flourish;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ShimmerSweep(
          progress: shimmer,
          child: Image.asset(
            AppImages.brandSloganTransparent,
            width: 240,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 14),
        _GoldFlourish(progress: flourish),
      ],
    );
  }
}

/// Moves a soft white highlight across [child], tinting only its own pixels.
class _ShimmerSweep extends StatelessWidget {
  const _ShimmerSweep({required this.progress, required this.child});

  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (context, child) {
        // Not started or finished: skip the shader entirely.
        if (progress.value == 0 || progress.value == 1) return child!;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: 0.55),
              Colors.white.withValues(alpha: 0.0),
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _SlideX(progress.value * 2 - 1),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Shifts a gradient horizontally by [percent] of the painted width.
class _SlideX extends GradientTransform {
  const _SlideX(this.percent);

  final double percent;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * percent, 0, 0);
}

class _GoldFlourish extends StatelessWidget {
  const _GoldFlourish({required this.progress});

  static const double _fullWidth = 54;

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.yellowColor.withValues(alpha: 0.0),
          AppColors.yellowColor,
          AppColors.yellowColor.withValues(alpha: 0.0),
        ],
      ),
      borderRadius: BorderRadius.circular(2),
    );
    return SizedBox(
      width: _fullWidth,
      height: 2.4,
      child: Center(
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, _) => Container(
            width: _fullWidth * progress.value,
            decoration: decoration,
          ),
        ),
      ),
    );
  }
}
