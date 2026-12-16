import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/features/seeAllBestView/presentation/views/see_all_best_view_widgets/see_all_best_view_body.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// "Most-viewed ads" screen.
class SeeAllBestView extends StatelessWidget {
  const SeeAllBestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: premiumAppBar(
        title: context.tr(LocaleKeys.bestView),
        icon: Icons.trending_up_rounded,
        titleSpacing: 0,
      ),
      body: const SeeAllBestViewBody(),
    );
  }
}
