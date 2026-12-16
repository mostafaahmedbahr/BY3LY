import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'dart:ui' as ui;

import 'package:by3ly/core/extensions/lang.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'premium_cta_button.dart';

/// Pinned bottom bar: an optional Back button and the Continue /
/// Publish call-to-action.
class AdFormBottomBar extends StatelessWidget {
  const AdFormBottomBar({
    super.key,
    required this.showBack,
    required this.isLastStep,
    required this.isEditMode,
    required this.busy,
    required this.onBack,
    required this.onNext,
  });

  final bool showBack;
  final bool isLastStep;
  final bool isEditMode;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final label = context.tr(
      !isLastStep
          ? LocaleKeys.next
          : (isEditMode ? LocaleKeys.editAd : LocaleKeys.publishAd),
    );
    // The chevron mirrors itself in RTL (`matchTextDirection`), so one
    // forward icon serves both directions.
    final icon = !isLastStep
        ? Icons.arrow_forward_ios_rounded
        : (isEditMode ? Icons.edit_rounded : Icons.rocket_launch_rounded);
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          top: BorderSide(color: context.colors.border.withValues(alpha: 0.6)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      // The direction follows the locale, like the arrow icons, so the
      // order of the buttons and the arrows always agree.
      child: Directionality(
        textDirection: context.isArabic
            ? ui.TextDirection.rtl
            : ui.TextDirection.ltr,
        child: Row(
          children: [
            if (showBack) ...[
              SizedBox(
                width: 116,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onBack,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
                  label: Text(context.tr(LocaleKeys.back)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.text,
                    side: BorderSide(
                      color: context.colors.border.withValues(alpha: 0.9),
                    ),
                    minimumSize: const Size(0, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: PremiumCtaButton(
                submitting: busy,
                label: label,
                icon: icon,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
