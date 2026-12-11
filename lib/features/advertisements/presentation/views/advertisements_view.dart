import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos_imple.dart';
import 'package:by3ly/features/advertisements/presentation/view_model/advertisements_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'advertisements_widgets/advertisements_view_body.dart';

class AdvertisementsView extends StatelessWidget {
  const AdvertisementsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AdvertisementsCubit(getIt.get<AdvertisementsRepoImpl>())
            ..fetchMyAds(),
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            shadowColor: AppColors.mainColor,
            surfaceTintColor: AppColors.mainColor,
            title: Text(
              context.tr(
                context.watch<ProfileCubit>().paymentsEnabled
                    ? LocaleKeys.adsAndPackages
                    : LocaleKeys.ads,
              ),
              style: TextStyle(
                color: AppColors.mainColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Add-ad lives in the layout's center button now (LayoutView),
          // which also refreshes this tab after publishing.
          body: const AdvertisementsViewBody(),
        ),
      ),
    );
  }
}
