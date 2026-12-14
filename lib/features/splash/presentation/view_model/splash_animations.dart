import 'package:flutter/animation.dart';

/// Intro animations for the splash, all driven by one controller so every
/// step stays in sync:
///
/// 0.00 ─ 0.75  logo fades in
/// 0.00 ─ 0.80  logo slides up
/// 0.10 ─ 1.00  logo scales with a soft overshoot
/// 0.50 ─ 0.85  gold flourish grows from the centre
/// 0.30 ─ 0.70  ambient glow and rings fade in
/// 0.60 ─ 1.00  light sweep across the wordmark
/// 0.75 ─ 1.00  loading dots fade in
class SplashAnimations {
  SplashAnimations(this.controller)
    : fade = _curve(controller, 0.0, 0.75, Curves.easeOutCubic),
      slide = Tween<Offset>(
        begin: const Offset(0, 0.10),
        end: Offset.zero,
      ).animate(_curve(controller, 0.0, 0.80, Curves.easeOutCubic)),
      scale = Tween<double>(
        begin: 0.90,
        end: 1.0,
      ).animate(_curve(controller, 0.1, 1.0, Curves.easeOutBack)),
      flourish = _curve(controller, 0.50, 0.85, Curves.easeOutCubic),
      ambient = _curve(controller, 0.30, 0.70, Curves.easeOut),
      shimmer = _curve(controller, 0.60, 1.0, Curves.easeInOutSine),
      footer = _curve(controller, 0.75, 1.0, Curves.easeOut);

  static const Duration duration = Duration(milliseconds: 2000);

  final AnimationController controller;
  final Animation<double> fade;
  final Animation<Offset> slide;
  final Animation<double> scale;
  final Animation<double> flourish;
  final Animation<double> ambient;
  final Animation<double> shimmer;
  final Animation<double> footer;

  static Animation<double> _curve(
    AnimationController parent,
    double begin,
    double end,
    Curve curve,
  ) => CurvedAnimation(
    parent: parent,
    curve: Interval(begin, end, curve: curve),
  );
}
