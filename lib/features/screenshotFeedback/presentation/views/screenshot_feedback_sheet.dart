import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'dart:typed_data';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// What the user picked in [ScreenshotFeedbackSheet].
enum ScreenshotFeedbackAction { reportProblem, suggestion }

/// Bottom sheet shown after a screenshot: report a problem, send a
/// suggestion, and a preview of the captured screen.
Future<ScreenshotFeedbackAction?> showScreenshotFeedbackSheet(
  BuildContext context,
  Uint8List screenshot,
) {
  return showModalBottomSheet<ScreenshotFeedbackAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => ScreenshotFeedbackSheet(screenshot: screenshot),
  );
}

class ScreenshotFeedbackSheet extends StatelessWidget {
  const ScreenshotFeedbackSheet({super.key, required this.screenshot});

  final Uint8List screenshot;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.colors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr(LocaleKeys.screenshotTaken),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: context.colors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(LocaleKeys.screenshotSheetHint),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              _ActionCard(
                icon: Icons.report_problem_rounded,
                iconColor: AppColors.redColor,
                title: context.tr(LocaleKeys.reportProblem),
                subtitle: context.tr(LocaleKeys.reportProblemSubtitle),
                onTap: () => Navigator.pop(
                  context,
                  ScreenshotFeedbackAction.reportProblem,
                ),
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.lightbulb_rounded,
                iconColor: AppColors.featuredColor,
                title: context.tr(LocaleKeys.submitSuggestion),
                subtitle: context.tr(LocaleKeys.submitSuggestionSubtitle),
                onTap: () =>
                    Navigator.pop(context, ScreenshotFeedbackAction.suggestion),
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  constraints: BoxConstraints(maxHeight: maxHeight * 0.5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.colors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.memory(
                      screenshot,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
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

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: context.colors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.colors.border.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: context.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
