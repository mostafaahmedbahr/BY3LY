import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/legal_content_model.dart';

/// Brand-gradient app bar with a per-page badge and title.
class LegalContentAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const LegalContentAppBar({super.key, required this.type});

  final LegalContentType type;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String get _titleKey => switch (type) {
    LegalContentType.about => LocaleKeys.aboutApp,
    LegalContentType.terms => LocaleKeys.termsAndConditions,
    LegalContentType.privacy => LocaleKeys.privacyPolicy,
  };

  IconData get _icon => switch (type) {
    LegalContentType.about => Icons.info_rounded,
    LegalContentType.terms => Icons.gavel_rounded,
    LegalContentType.privacy => Icons.privacy_tip_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.darkMainColor,
              AppColors.mainColor,
              AppColors.secondColor,
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: Icon(_icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr(_titleKey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
