import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_states.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows how many ads the user can still publish without paying
/// (`ads_limit` from the profile).
class RemainingAdsBanner extends StatelessWidget {
  const RemainingAdsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileStates>(
      builder: (context, state) {
        final profileCubit = context.read<ProfileCubit>();
        final adsLimit = profileCubit.user?.adsLimit;
        // Nothing to show before the profile loads, or when payments are
        // switched off (publishing is always free then).
        if (adsLimit == null || !profileCubit.paymentsEnabled) {
          return const SizedBox.shrink();
        }
        final hasAds = adsLimit > 0;
        final color = hasAds ? AppColors.mainColor : Colors.orange;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                hasAds ? Icons.campaign_rounded : Icons.info_outline_rounded,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasAds
                      ? context.tr(
                          LocaleKeys.remainingAdsLabel,
                          args: ['$adsLimit'],
                        )
                      : context.tr(LocaleKeys.noRemainingAds),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.colors.text,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
