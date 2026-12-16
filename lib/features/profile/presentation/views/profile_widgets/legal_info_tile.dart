import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'compact_settings_tile.dart';

/// Expandable row with the about, terms and privacy policy pages.
class LegalInfoTile extends StatelessWidget {
  const LegalInfoTile({super.key});

  @override
  Widget build(BuildContext context) {
    // The Material keeps the ExpansionTile's ink splash above the card's
    // decoration instead of hidden behind it.
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        visualDensity: VisualDensity.compact,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.only(bottom: 4),
        dense: true,
        leading: const SettingsIconBox(imagePath: AppImages.bookOpen),
        title: Text(
          context.tr(LocaleKeys.legalInfo),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: settingsTitleStyle(context),
        ),
        subtitle: Text(
          context.tr(LocaleKeys.legalInfoMsg),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.textStyle10W400Gray(context).copyWith(fontSize: 9.5),
        ),
        trailing: Icon(
          Icons.expand_more_rounded,
          size: 20,
          color: context.colors.textSecondary,
        ),
        children: [
          CompactSettingsTile(
            title: context.tr(LocaleKeys.aboutApp),
            imagePath: AppImages.globe,
            onTap: () => context.pushNamed(Routes.aboutView),
          ),
          CompactSettingsTile(
            title: context.tr(LocaleKeys.termsAndConditions),
            imagePath: AppImages.bookOpen,
            onTap: () => context.pushNamed(Routes.termsView),
          ),
          CompactSettingsTile(
            title: context.tr(LocaleKeys.privacyPolicy),
            imagePath: AppImages.shield,
            onTap: () => context.pushNamed(Routes.privacyPolicyView),
          ),
        ],
      ),
    );
  }
}
