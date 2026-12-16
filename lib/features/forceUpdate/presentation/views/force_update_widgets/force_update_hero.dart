import 'package:flutter/material.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'force_update_badge.dart';

/// Top part of the screen: brand logo fading in and the pulsing update badge
/// popping in.
class ForceUpdateHero extends StatelessWidget {
  const ForceUpdateHero({super.key, required this.intro, required this.pulse});

  final Animation<double> intro;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.46,
      child: SafeArea(
        bottom: false,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 18.h,
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: intro,
                  curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
                ),
                child: Image.asset(
                  AppImages.brandSloganTransparent,
                  width: 120.w,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 40.h),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1.0).animate(
                  CurvedAnimation(
                    parent: intro,
                    curve: const Interval(0.1, 0.8, curve: Curves.easeOutBack),
                  ),
                ),
                child: ForceUpdateBadge(pulse: pulse),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
