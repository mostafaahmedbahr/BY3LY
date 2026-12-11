import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../main_importants.dart';

/// Full-screen blocker shown when the installed build does not match the
/// version the backend asks for. It cannot be dismissed: back is disabled and
/// the only action opens the store listing.
///
/// Layout: brand gradient hero (logo + pulsing update badge) on top, a
/// rounded sheet below with the message, version chips and the store button.
class ForceUpdateView extends StatefulWidget {
  const ForceUpdateView({
    super.key,
    this.storeUrl,
    this.message,
    this.currentVersion,
    this.requiredVersion,
  });

  final String? storeUrl;

  /// Backend `update_message`; falls back to the localized default text.
  final String? message;

  final String? currentVersion;
  final String? requiredVersion;

  @override
  State<ForceUpdateView> createState() => _ForceUpdateViewState();
}

class _ForceUpdateViewState extends State<ForceUpdateView>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  bool _opening = false;

  bool get _isIos => !kIsWeb && Platform.isIOS;

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _openStore() async {
    if (_opening) return;
    setState(() => _opening = true);
    final url = widget.storeUrl;
    final uri = url == null ? null : Uri.tryParse(url);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    setState(() => _opening = false);
    if (!opened) {
      Toast.showErrorToast(
        msg: LocaleKeys.theLinkCannotBeOpened.tr(),
        context: context,
      );
    }
  }

  Animation<double> _interval(double begin, double end) => CurvedAnimation(
    parent: _intro,
    curve: Interval(begin, end, curve: Curves.easeOutCubic),
  );

  Widget _reveal({required double begin, required Widget child}) {
    final anim = _interval(begin, (begin + 0.5).clamp(0.0, 1.0));
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.darkMainColor,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.darkMainColor,
                AppColors.mainColor,
                AppColors.secondColor,
              ],
              stops: [0.0, 0.6, 1.0],
            ),
          ),
          child: Column(
            children: [
              // ── Hero ──────────────────────────────────────────────
              SizedBox(
                height: size.height * 0.46,
                child: SafeArea(
                  bottom: false,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 18.h,
                        child: FadeTransition(
                          opacity: _interval(0.0, 0.5),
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
                              parent: _intro,
                              curve: const Interval(
                                0.1,
                                0.8,
                                curve: Curves.easeOutBack,
                              ),
                            ),
                          ),
                          child: _UpdateBadge(pulse: _pulse),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Sheet ─────────────────────────────────────────────
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: context.appBackground,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32.r),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 30,
                        offset: Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(26.w, 30.h, 26.w, 20.h),
                      child: Column(
                        children: [
                          _reveal(
                            begin: 0.25,
                            child: Text(
                              LocaleKeys.forceUpdateTitle.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w800,
                                color: context.appText,
                              ),
                            ),
                          ),
                          Gap(12.h),
                          _reveal(
                            begin: 0.32,
                            child: Text(
                              widget.message ??
                                  LocaleKeys.forceUpdateMessage.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                height: 1.7,
                                color: context.appTextSecondary,
                              ),
                            ),
                          ),
                          if (widget.requiredVersion != null) ...[
                            Gap(22.h),
                            _reveal(
                              begin: 0.4,
                              child: _VersionRow(
                                current: widget.currentVersion,
                                required: widget.requiredVersion!,
                              ),
                            ),
                          ],
                          const Spacer(),
                          _reveal(
                            begin: 0.48,
                            child: _StoreButton(
                              label: LocaleKeys.updateNow.tr(),
                              isIos: _isIos,
                              loading: _opening,
                              onTap: _openStore,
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
      ),
    );
  }
}

/// White disc with the update icon and two expanding gold rings.
class _UpdateBadge extends StatelessWidget {
  const _UpdateBadge({required this.pulse});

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
                _ring(((pulse.value + offset) % 1.0), core),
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

  Widget _ring(double t, double core) {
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

/// `1.1.1  →  2.0.0` — the installed version faded, the new one highlighted.
class _VersionRow extends StatelessWidget {
  const _VersionRow({required this.current, required this.required});

  final String? current;
  final String required;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: context.appBorder.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (current != null) ...[
              _chip(context, 'v$current', highlighted: false),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18.r,
                  color: context.appTextSecondary,
                ),
              ),
            ],
            _chip(context, 'v$required', highlighted: true),
          ],
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, String text, {required bool highlighted}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: highlighted
            ? const LinearGradient(
                colors: [AppColors.mainColor, AppColors.secondColor],
              )
            : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: highlighted ? FontWeight.w800 : FontWeight.w500,
          color: highlighted ? Colors.white : context.appTextSecondary,
          decoration: highlighted ? null : TextDecoration.lineThrough,
          decorationColor: context.appTextSecondary,
        ),
      ),
    );
  }
}

/// Gradient pill button with the platform's store icon.
class _StoreButton extends StatelessWidget {
  const _StoreButton({
    required this.label,
    required this.isIos,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final bool isIos;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        gradient: const LinearGradient(
          colors: [AppColors.mainColor, AppColors.secondColor],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainColor.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: loading ? null : onTap,
          child: SizedBox(
            height: 58.h,
            width: double.infinity,
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 22.r,
                      height: 22.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isIos ? Icons.apple_rounded : Icons.shop_rounded,
                          size: 22.r,
                          color: Colors.white,
                        ),
                        Gap(10.w),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
