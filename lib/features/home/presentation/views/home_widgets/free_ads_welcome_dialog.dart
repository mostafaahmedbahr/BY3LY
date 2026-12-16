import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'free_ads_welcome_header.dart';
import 'free_ads_welcome_parts.dart';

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
              color: context.colors.surface,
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
                FreeAdsWelcomeHeader(
                  counter: _counter,
                  count: widget.freeAdsCount,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr(LocaleKeys.freeAdsWelcomeTitle),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.colors.text,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr(LocaleKeys.freeAdsWelcomeSubtitle),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(LocaleKeys.freeAdsWelcomeMessage),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      if (expiry != null) ...[
                        const SizedBox(height: 14),
                        FreeAdsExpiryChip(text: expiry),
                      ],
                      const SizedBox(height: 22),
                      FreeAdsPublishButton(
                        label: context.tr(LocaleKeys.publishFirstAd),
                        onTap: () => Navigator.pop(context, true),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          context.tr(LocaleKeys.later),
                          style: TextStyle(
                            color: context.colors.textSecondary,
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
