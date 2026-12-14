import 'package:flutter/material.dart';

/// Status / action colours used across the "my ads" screens.
abstract final class AdPalette {
  /// "Pause" action (the ad is active and can be paused).
  static const Color pause = Color(0xffF59E0B);

  /// "Resume" action and the active status dot.
  static const Color resume = Color(0xff34C759);

  /// Inactive status pill.
  static const Color inactive = Color(0xff9AA0A6);

  static Color toggleColor(bool isActive) => isActive ? pause : resume;

  static IconData toggleIcon(bool isActive) => isActive
      ? Icons.pause_circle_outline_rounded
      : Icons.play_circle_outline_rounded;
}
