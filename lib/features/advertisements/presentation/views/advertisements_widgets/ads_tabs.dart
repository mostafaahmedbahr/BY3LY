import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/ads_tab.dart';
import '../../view_model/advertisements_cubit.dart';
import '../../view_model/advertisements_states.dart';

/// "My ads" title with the horizontally scrolling tab pills and their
/// counters.
class AdsTabs extends StatelessWidget {
  const AdsTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.myAdsTitle),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: context.colors.text,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: BlocBuilder<AdvertisementsCubit, AdvertisementsStates>(
            builder: (context, _) {
              final cubit = context.read<AdvertisementsCubit>();
              return ListView.separated(
                itemCount: AdsTab.values.length,
                scrollDirection: Axis.horizontal,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final tab = AdsTab.values[index];
                  return _TabPill(
                    label: context.tr(tab.labelKey),
                    count: cubit.countFor(tab),
                    selected: cubit.selectedTab == tab,
                    onTap: () => cubit.selectTab(tab),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? AppColors.mainColor : context.colors.surface,
          border: Border.all(
            color: selected ? AppColors.mainColor : context.colors.border,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.mainColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected ? Colors.white : context.colors.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.25)
                    : context.colors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : AppColors.mainColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
