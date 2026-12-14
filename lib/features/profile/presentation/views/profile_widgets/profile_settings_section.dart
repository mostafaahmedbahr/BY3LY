import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/features/changeLang/presentation/views/change_lang_view.dart';
import 'package:by3ly/features/deleteAccount/presentation/views/delete_account_view.dart';
import 'package:by3ly/features/helpSupport/presentation/views/help_support_view.dart';
import 'package:by3ly/features/privacy/presentation/views/privacy_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';

import 'compact_settings_tile.dart';
import 'legal_info_tile.dart';
import 'logout_button.dart';
import 'profile_navigation.dart';
import 'profile_section_card.dart';
import 'theme_mode_switch.dart';

/// "Settings" title, the settings card and the sign-out button.
class ProfileSettingsSection extends StatelessWidget {
  const ProfileSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            context.tr(LocaleKeys.settings),
            style: AppStyles.textStyle16W500Black.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ProfileSectionCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              CompactSettingsTile(
                title: context.tr(LocaleKeys.reportingAndSupport),
                iconData: CupertinoIcons.headphones,
                onTap: () => pushProfilePage(context, const HelpSupportView()),
              ),
              const SettingsDivider(),
              CompactSettingsTile(
                title: context.tr(LocaleKeys.privacy),
                imagePath: AppImages.shield,
                onTap: () => pushProfilePage(context, const PrivacyView()),
              ),
              const SettingsDivider(),
              CompactSettingsTile(
                title: context.tr(LocaleKeys.changePassword),
                imagePath: AppImages.lock,
                onTap: () => context.pushNamed(Routes.changePasswordView),
              ),
              const SettingsDivider(),
              CompactSettingsTile(
                title: context.tr(LocaleKeys.changeLang),
                imagePath: AppImages.lang,
                onTap: () => showChangeLangSheet(context),
              ),
              const SettingsDivider(),
              const ThemeModeSwitch(),
              const SettingsDivider(),
              const LegalInfoTile(),
              const SettingsDivider(),
              CompactSettingsTile(
                title: context.tr(LocaleKeys.deleteAccount),
                imagePath: AppImages.trash,
                tintColor: AppColors.redColor,
                onTap: () =>
                    pushProfilePage(context, const DeleteAccountView()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const LogoutButton(),
      ],
    );
  }
}
