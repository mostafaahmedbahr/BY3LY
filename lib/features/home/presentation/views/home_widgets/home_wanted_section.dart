import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/features/wanted/data/models/wanted_model.dart';
import 'package:by3ly/features/wanted/presentation/views/wanted_navigation.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import 'section_header.dart';

/// "ناقصني" section: a card to post a free request, then the latest
/// requests. The card stays when there are none, so the first can be posted.
class HomeWantedSection extends StatelessWidget {
  const HomeWantedSection({super.key, required this.wanted});

  final List<WantedModel> wanted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          SectionHeader(
            title: context.tr(LocaleKeys.wanted),
            actionLabel: context.tr(LocaleKeys.seeAll),
            onAction: () => WantedNavigation.openList(context),
          ),
          const SizedBox(height: 12),
          const _AddWantedCard(),
          if (wanted.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 230,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemCount: wanted.length,
                separatorBuilder: (_, _) => Gap(12.w),
                itemBuilder: (context, index) {
                  final item = wanted[index];
                  return SizedBox(
                    width: 165,
                    child: ProductGridCard(
                      imageUrl: item.image ?? '',
                      title: item.name ?? '',
                      location: item.location,
                      date: item.day,
                      onTap: () =>
                          WantedNavigation.openDetails(context, item.id),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tinted card inviting the user to post a free request.
class _AddWantedCard extends StatelessWidget {
  const _AddWantedCard();

  static final _radius = BorderRadius.circular(16);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: AppColors.mainColor.withValues(alpha: 0.08),
        borderRadius: _radius,
        child: InkWell(
          onTap: () => WantedNavigation.openAdd(context),
          borderRadius: _radius,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: _radius,
              border: Border.all(
                color: AppColors.mainColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.manage_search_rounded,
                  size: 30,
                  color: context.colors.accent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(LocaleKeys.addWanted),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.colors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr(LocaleKeys.wantedHint),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.add_circle_rounded,
                  size: 28,
                  color: context.colors.accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
