import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Two thin gold rings that expand and fade out, half a cycle apart.
class SplashRipples extends StatelessWidget {
  const SplashRipples({super.key, required this.loop});

  final Animation<double> loop;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size.square(_RipplePainter.maxRadius * 2),
        painter: _RipplePainter(loop),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.loop) : super(repaint: loop);

  static const double minRadius = 80;
  static const double maxRadius = 180;
  static const int rings = 2;

  final Animation<double> loop;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < rings; i++) {
      final progress = (loop.value + i / rings) % 1.0;
      final eased = Curves.easeOut.transform(progress);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * (1 - progress) + 0.4
        ..color = AppColors.yellowColor.withValues(
          alpha: 0.35 * (1 - progress),
        );
      canvas.drawCircle(
        center,
        minRadius + (maxRadius - minRadius) * eased,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => oldDelegate.loop != loop;
}
