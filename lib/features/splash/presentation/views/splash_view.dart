import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';
import 'package:by3ly/features/forceUpdate/presentation/views/force_update_view.dart';
import 'package:by3ly/features/forceUpdate/presentation/views/force_update_watcher.dart';
import 'package:by3ly/features/layout/presentation/views/layout_view.dart';
import 'package:by3ly/features/onBoarding/presentation/views/on_boarding_view.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:flutter/material.dart';

/// Premium splash — brand gradient background, the transparent بيعلي
/// wordmark fading/sliding in, and a gold hairline flourish under the
/// localized tagline. Auto-navigates once the intro completes.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  /// Started with the intro animation so the version check adds no delay.
  late final Future<ForceUpdateResult> _updateCheck;

  @override
  void initState() {
    super.initState();
    _updateCheck = ForceUpdateService.check();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    )..forward().then((_) => _goNext());

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
    );
    _slide = Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.80, curve: Curves.easeOutCubic),
          ),
        );
    _scale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 1.0, curve: Curves.easeOutBack),
      ),
    );
  }

  Future<void> _goNext() async {
    final update = await _updateCheck;
    if (!mounted) return;
    if (update.isRequired) ForceUpdateWatcher.isShowing = true;
    final Widget next = update.isRequired
        ? ForceUpdateView(
            storeUrl: update.storeUrl,
            message: update.message,
          )
        : (CacheTokenManger.userToken != null || GuestGuard.isGuest)
        ? const LayoutView()
        : const OnBoardingView();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => next,
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
        child: Stack(
          children: [
            // Soft glow behind the logo for depth.
            Positioned(
              top: MediaQuery.of(context).size.height * 0.18,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.yellowColor.withValues(alpha: 0.28),
                        AppColors.yellowColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AppImages.brandSloganTransparent,
                          width: 240,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 14),
                        // Gold flourish — a small premium divider.
                        Container(
                          height: 2.4,
                          width: 54,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.yellowColor.withValues(alpha: 0.0),
                                AppColors.yellowColor,
                                AppColors.yellowColor.withValues(alpha: 0.0),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
