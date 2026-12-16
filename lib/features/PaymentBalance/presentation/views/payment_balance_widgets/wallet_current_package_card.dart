import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../packages/data/models/packages_model.dart';
import '../../../../packages/presentation/view_model/packages_cubit.dart';
import '../../../../packages/presentation/view_model/packages_states.dart';
import '../../../../packages/presentation/views/packages_widgets/packages_formatters.dart';

/// The user's subscribed package: name, end date and remaining ads.
/// Renders nothing when there is no subscription.
class WalletCurrentPackageCard extends StatelessWidget {
  const WalletCurrentPackageCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PackagesCubit, PackagesStates>(
      builder: (context, state) {
        final current = context
            .read<PackagesCubit>()
            .allPackages
            .where((p) => p.isSubscribed == true)
            .firstOrNull;
        if (current == null) return const SizedBox.shrink();
        return _CurrentPackageCard(package: current);
      },
    );
  }
}

class _CurrentPackageCard extends StatelessWidget {
  const _CurrentPackageCard({required this.package});

  final Package package;

  @override
  Widget build(BuildContext context) {
    const gold = AppColors.yellowColor;
    final secondary = context.colors.textSecondary;
    final remainingAds = package.remainingAds;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withValues(alpha: 0.55), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: gold.withValues(alpha: 0.7),
                width: 1.3,
              ),
            ),
            child: const Icon(
              Icons.card_membership_rounded,
              color: gold,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(LocaleKeys.currentPackageLabel),
                  style: TextStyle(
                    fontSize: 11,
                    color: secondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  package.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${context.tr(LocaleKeys.expiresOn)}: '
                        '${formatDay(package.endsAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: secondary),
                      ),
                    ),
                    if (remainingAds != null)
                      Text(
                        '$remainingAds ${context.tr(LocaleKeys.adsCount)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mainColor,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
