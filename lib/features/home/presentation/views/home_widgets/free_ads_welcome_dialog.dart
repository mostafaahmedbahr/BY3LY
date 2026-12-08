import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// One-time welcome dialog shown on home to a newly registered account,
/// telling them how many ads they can publish for free.
///
/// Returns `true` when the user taps "publish your first ad".
class FreeAdsWelcomeDialog extends StatefulWidget {
  const FreeAdsWelcomeDialog({
    super.key,
    required this.freeAdsCount,
    this.expiresAt,
  });

  final int freeAdsCount;
  final DateTime? expiresAt;

  static Future<bool> show(
    BuildContext context, {
    required int freeAdsCount,
    DateTime? expiresAt,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, _, _) => FreeAdsWelcomeDialog(
        freeAdsCount: freeAdsCount,
        expiresAt: expiresAt,
      ),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: curved, child: child),
        );
      },
    );
    return result ?? false;
  }

  @override
  State<FreeAdsWelcomeDialog> createState() => _FreeAdsWelcomeDialogState();
}

class _FreeAdsWelcomeDialogState extends State<FreeAdsWelcomeDialog>
    with SingleTickerProviderStateMixin {
  /// Counts the number up from 0 once the dialog is on screen.
  late final AnimationController _counter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _counter.forward();
    });
  }

  @override
  void dispose() {
    _counter.dispose();
    super.dispose();
  }

  String? _formattedExpiry(BuildContext context) {
    final date = widget.expiresAt;
    if (date == null) return null;
    final formatted = DateFormat(
      'd MMMM yyyy',
      context.locale.languageCode,
    ).format(date.toLocal());
    return context.tr(LocaleKeys.freeAdsValidUntil, args: [formatted]);
  }

  @override
  Widget build(BuildContext context) {
    final expiry = _formattedExpiry(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mainColor.withValues(alpha: 0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Header(counter: _counter, count: widget.freeAdsCount),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr(LocaleKeys.freeAdsWelcomeTitle),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr(LocaleKeys.freeAdsWelcomeSubtitle),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(LocaleKeys.freeAdsWelcomeMessage),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      if (expiry != null) ...[
                        const SizedBox(height: 14),
                        _ExpiryChip(text: expiry),
                      ],
                      const SizedBox(height: 22),
                      _PrimaryButton(
                        label: context.tr(LocaleKeys.publishFirstAd),
                        onTap: () => Navigator.pop(context, true),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          context.tr(LocaleKeys.later),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Green gradient band with a gift badge and the animated free-ads count.
class _Header extends StatelessWidget {
  const _Header({required this.counter, required this.count});

  final AnimationController counter;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.mainColor, AppColors.secondColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Soft decorative circles in the background.
          PositionedDirectional(
            top: -40,
            start: -30,
            child: _Bubble(size: 110, opacity: 0.08),
          ),
          PositionedDirectional(
            bottom: -50,
            end: -20,
            child: _Bubble(size: 130, opacity: 0.07),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.yellowColor,
                  size: 30,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: counter,
                builder: (_, _) {
                  final value =
                      (count * Curves.easeOutCubic.transform(counter.value))
                          .round();
                  return Text(
                    '$value',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Text(
                context.tr(LocaleKeys.freeAdsWelcomeCountLabel),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ExpiryChip extends StatelessWidget {
  const _ExpiryChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.yellowColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.schedule_rounded,
            size: 16,
            color: AppColors.yellowColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Same gradient CTA style as the login/register buttons.
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.mainColor, AppColors.secondColor],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.mainColor.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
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
