import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/on_boarding_slide_data.dart';
import 'on_boarding_illustration.dart';

/// One onboarding page: the illustration fills the free height, with the
/// title and body beneath it.
class OnBoardingSlide extends StatelessWidget {
  const OnBoardingSlide({super.key, required this.slide});

  final OnBoardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Expanded(
            child: Center(child: OnBoardingIllustration(image: slide.image)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 14, 30, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr(slide.titleKey),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr(slide.bodyKey),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.80),
                    fontSize: 13.5,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
