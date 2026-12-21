import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/my_ads_data_model.dart';
import '../../view_model/advertisements_cubit.dart';
import 'ad_actions.dart';
import 'ad_palette.dart';

/// Bottom sheet with the seller's options for one of their ads: edit,
/// pause/resume and delete.
///
/// [context] must be under [AdvertisementsCubit]; actions run on it after
/// the sheet closes.
Future<void> showAdOptionsSheet(BuildContext context, Ads ad) {
  /// Closes the sheet, then runs [action] with the page's context.
  VoidCallback run(BuildContext sheetContext, Future<void> Function() action) =>
      () {
        Navigator.pop(sheetContext);
        action();
      };

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 8),
            _OptionTile(
              icon: Icons.edit_outlined,
              title: context.tr(LocaleKeys.editAdAction),
              onTap: run(sheetContext, () async {
                if (await AdActions.edit(context, ad) && context.mounted) {
                  context.read<AdvertisementsCubit>().fetchMyAds();
                }
              }),
            ),
            _OptionTile(
              icon: AdPalette.toggleIcon(ad.isActive),
              title: context.tr(AdActions.toggleLabelKey(ad)),
              color: AdPalette.toggleColor(ad.isActive),
              onTap: run(sheetContext, () async {
                if (await AdActions.confirmTogglePause(context, ad) &&
                    context.mounted) {
                  context.read<AdvertisementsCubit>().fetchMyAds();
                }
              }),
            ),
            _OptionTile(
              icon: Icons.delete_outline_rounded,
              title: context.tr(LocaleKeys.deleteAd),
              color: AppColors.redColor,
              onTap: run(
                sheetContext,
                () => AdActions.confirmDelete(context, ad),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: context.colors.border,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

/// One sheet row: icon in a tinted square, label and a trailing arrow.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color = AppColors.mainColor,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.colors.text,
                ),
              ),
            ),
            Icon(
              context.isArabic
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              size: 15,
              color: context.colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
