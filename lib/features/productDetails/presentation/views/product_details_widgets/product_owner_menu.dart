import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The seller's overflow menu on their own ad: a single pause or resume item.
class ProductOwnerMenu extends StatelessWidget {
  const ProductOwnerMenu({
    super.key,
    required this.isPaused,
    required this.onSelected,
  });

  final bool isPaused;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '',
      color: context.colors.surface,
      icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
      onSelected: (_) => onSelected(),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: isPaused ? 'resume' : 'pause',
          child: Row(
            children: [
              Icon(
                isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                size: 20,
                color: AppColors.mainColor,
              ),
              const SizedBox(width: 10),
              Text(
                (isPaused ? LocaleKeys.resumeAd : LocaleKeys.pauseAd).tr(),
                style: TextStyle(color: context.colors.text),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
