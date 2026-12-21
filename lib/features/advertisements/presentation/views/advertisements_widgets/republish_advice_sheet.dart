import 'package:by3ly/core/shared_widgets/custom_button.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/ad_form_step.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/republish_advice_model.dart';

/// What the user picked: edit the ad at [editStep], or continue when null.
typedef RepublishChoice = ({AdFormStep? editStep});

/// Shows [advice]. [republish] only changes the label of "continue".
/// Returns null when dismissed.
Future<RepublishChoice?> showRepublishAdviceSheet(
  BuildContext context, {
  required RepublishAdvice advice,
  required bool republish,
}) {
  return showModalBottomSheet<RepublishChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => RepublishAdviceSheet(advice: advice, republish: republish),
  );
}

/// The form step a tip's action opens.
AdFormStep adviceEditStep(String? action) => switch (action) {
  'edit_price' => AdFormStep.price,
  'edit_images' => AdFormStep.images,
  'edit_description' => AdFormStep.details,
  _ => AdFormStep.values.first,
};

/// Headline, views comparison, up to three tips, then "improve" / "continue".
class RepublishAdviceSheet extends StatelessWidget {
  const RepublishAdviceSheet({
    super.key,
    required this.advice,
    required this.republish,
  });

  final RepublishAdvice advice;
  final bool republish;

  void _edit(BuildContext context, String? action) =>
      Navigator.pop(context, (editStep: adviceEditStep(action)));

  @override
  Widget build(BuildContext context) {
    final comparison = advice.comparison;
    final headline = advice.headline?.trim() ?? '';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: AppColors.mainColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.tips_and_updates_outlined,
                size: 28,
                color: context.colors.accent,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              headline.isNotEmpty
                  ? headline
                  : context.tr(LocaleKeys.republishAdviceTitle),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                fontWeight: FontWeight.bold,
                color: context.colors.text,
              ),
            ),
            const SizedBox(height: 16),
            if (comparison != null) ...[
              _ViewsComparison(comparison: comparison),
              const SizedBox(height: 12),
            ],
            for (final tip in advice.tips)
              _TipTile(
                tip: tip,
                onTap: advice.canEdit ? () => _edit(context, tip.action) : null,
              ),
            const SizedBox(height: 8),
            if (advice.canEdit)
              CustomButton(
                radius: 12,
                btnText: Text(
                  context.tr(LocaleKeys.improveAd),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => _edit(
                  context,
                  advice.tips.isEmpty ? null : advice.tips.first.action,
                ),
              ),
            if (advice.canContinue) ...[
              const SizedBox(height: 10),
              CustomButton(
                radius: 12,
                btnColor: context.colors.surface,
                btnText: Text(
                  context.tr(
                    republish
                        ? LocaleKeys.continueRepublish
                        : LocaleKeys.continueResume,
                  ),
                  style: TextStyle(
                    color: context.colors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => Navigator.pop(context, (editStep: null)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The ad's views, the median and the best of similar ads.
class _ViewsComparison extends StatelessWidget {
  const _ViewsComparison({required this.comparison});

  final AdComparison comparison;

  @override
  Widget build(BuildContext context) {
    final scope = comparison.scopeName?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            [
              context.tr(LocaleKeys.viewsComparison),
              if (scope.isNotEmpty) scope,
            ].join(' - '),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: context.colors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(
                label: context.tr(LocaleKeys.yourAdViews),
                value: comparison.yourViews,
                highlighted: true,
              ),
              _Stat(
                label: context.tr(LocaleKeys.medianViews),
                value: comparison.medianViews,
              ),
              _Stat(
                label: context.tr(LocaleKeys.topViews),
                value: comparison.topViews,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final int? value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '${value ?? '-'}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: highlighted ? context.colors.accent : context.colors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// One tip; tapping it opens the edit form at the matching step.
class _TipTile extends StatelessWidget {
  const _TipTile({required this.tip, required this.onTap});

  final RepublishTip tip;
  final VoidCallback? onTap;

  static final _radius = BorderRadius.circular(14);

  IconData get _icon => switch (tip.code) {
    'views_low' => Icons.visibility_outlined,
    'price_high' => Icons.payments_outlined,
    'few_images' => Icons.photo_library_outlined,
    'short_description' => Icons.description_outlined,
    'low_saves' => Icons.favorite_border_rounded,
    _ => Icons.lightbulb_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: _radius,
            border: Border.all(color: context.colors.border),
          ),
          child: Row(
            children: [
              Icon(_icon, size: 22, color: context.colors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tip.title ?? '',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: context.colors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tip.body ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: context.colors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
