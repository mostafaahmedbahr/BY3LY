import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../packages/presentation/views/packages_widgets/packages_app_bar.dart';
import 'privacy_widgets/privacy_view_body.dart';

/// The privacy settings screen. Uses the app-wide [PrivacyCubit].
class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PackagesAppBar(
        title: context.tr(LocaleKeys.privacySettings),
        icon: Icons.shield_rounded,
        framedIcon: true,
      ),
      body: const PrivacyViewBody(),
    );
  }
}
