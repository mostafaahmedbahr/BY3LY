import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton block shown while content loads.
class SimmerLoading extends StatelessWidget {
  const SimmerLoading({
    super.key,
    this.height,
    this.width,
    this.raduis,
    this.animate = true,
  });
  final double? height;
  final double? width;
  final double? raduis;

  /// Set to false when an ancestor already runs a single [Shimmer] for the
  /// whole skeleton (e.g. the home loading page). Avoids one ticking
  /// AnimationController per block.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(raduis ?? 10),
      ),
    );
    if (!animate) return box;
    return Shimmer.fromColors(
      // Calm, soft loading shimmer (no harsh grey/teal flashing).
      baseColor: context.colors.shimmerBase,
      highlightColor: context.colors.shimmerHighlight,
      period: const Duration(milliseconds: 1600),
      child: box,
    );
  }
}
