import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'help_support_widgets/help_support_view_body.dart';

class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: premiumAppBar(
        title: context.tr(LocaleKeys.helpAndSupport),
        icon: Icons.headset_mic_rounded,
        titleSpacing: 0,
      ),
      body: const HelpSupportViewBody(),
    );
  }
}
