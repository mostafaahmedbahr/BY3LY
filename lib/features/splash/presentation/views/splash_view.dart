import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';
import 'package:by3ly/features/splash/presentation/view_model/splash_animations.dart';
import 'package:by3ly/features/splash/presentation/view_model/splash_destination.dart';
import 'package:by3ly/features/splash/presentation/views/widgets/splash_background.dart';
import 'package:by3ly/features/splash/presentation/views/widgets/splash_fade_route.dart';
import 'package:by3ly/features/splash/presentation/views/widgets/splash_loading_dots.dart';
import 'package:by3ly/features/splash/presentation/views/widgets/splash_logo.dart';
import 'package:flutter/material.dart';

/// Brand splash: animates the wordmark in over a living background, then
/// navigates once both the intro and the force-update check are done.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  /// One-shot intro (logo entrance, shimmer, flourish).
  late final AnimationController _intro;

  /// Endless loop for the glow pulse, rings and loading dots.
  late final AnimationController _loop;

  late final SplashAnimations _animations;

  /// Started alongside the intro so the version check adds no delay.
  late final Future<ForceUpdateResult> _updateCheck;

  @override
  void initState() {
    super.initState();
    _updateCheck = ForceUpdateService.check();
    _loop = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..repeat();
    _intro = AnimationController(
      duration: SplashAnimations.duration,
      vsync: this,
    );
    _animations = SplashAnimations(_intro);
    _intro.forward().then((_) => _goNext());
  }

  Future<void> _goNext() async {
    final update = await _updateCheck;
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(SplashFadeRoute(page: SplashDestination.resolve(update)));
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SplashBackground(
        loop: _loop,
        reveal: _animations.ambient,
        child: Stack(
          alignment: Alignment.center,
          children: [
            FadeTransition(
              opacity: _animations.fade,
              child: SlideTransition(
                position: _animations.slide,
                child: ScaleTransition(
                  scale: _animations.scale,
                  child: SplashLogo(
                    shimmer: _animations.shimmer,
                    flourish: _animations.flourish,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: MediaQuery.paddingOf(context).bottom + 48,
              child: FadeTransition(
                opacity: _animations.footer,
                child: SplashLoadingDots(loop: _loop),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
