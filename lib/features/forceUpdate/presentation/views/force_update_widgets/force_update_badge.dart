import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// White disc with the update icon and two expanding gold rings.
class ForceUpdateBadge extends StatelessWidget {
  const ForceUpdateBadge({super.key, required this.pulse});

  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final core = 104.r;
    return SizedBox(
      width: core * 2,
      height: core * 2,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final offset in const [0.0, 0.5])
                _PulseRing(t: (pulse.value + offset) % 1.0, core: core),
              child!,
            ],
          );
        },
        child: Container(
          width: core,
          height: core,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.yellowColor.withValues(alpha: 0.35),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.rocket_launch_rounded,
                size: 46.r,
                color: AppColors.mainColor,
              ),
              PositionedDirectional(
                top: 14.r,
                end: 14.r,
                child: Container(
                  width: 22.r,
                  height: 22.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.yellowColor,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: Icon(
                    Icons.arrow_upward_rounded,
                    size: 12.r,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One gold ring; [t] (0..1) grows it from the disc size to twice that
/// while it fades out.
class _PulseRing extends StatelessWidget {
  const _PulseRing({required this.t, required this.core});

  final double t;
  final double core;

  @override
  Widget build(BuildContext context) {
    final d = core * (1 + t);
    return Opacity(
      opacity: (1 - t) * 0.55,
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.yellowColor, width: 2),
        ),
      ),
    );
  }
}
