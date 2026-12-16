import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/advertisements_cubit.dart';
import 'advertisements_widgets/advertisements_view_body.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos.dart';

/// "My ads" tab of the layout. Adding an ad lives in the layout's center
/// button, which also refreshes this tab after publishing.
class AdvertisementsView extends StatelessWidget {
  const AdvertisementsView({super.key});

  @override
  Widget build(BuildContext context) {
    final paymentsEnabled = context.watch<ProfileCubit>().paymentsEnabled;
    return BlocProvider(
      create: (_) =>
          AdvertisementsCubit(getIt.get<AdvertisementsRepo>())..fetchMyAds(),
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: context.colors.surface,
            shadowColor: AppColors.mainColor,
            surfaceTintColor: AppColors.mainColor,
            title: Text(
              context.tr(
                paymentsEnabled ? LocaleKeys.adsAndPackages : LocaleKeys.ads,
              ),
              style: const TextStyle(
                color: AppColors.mainColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: const AdvertisementsViewBody(),
        ),
      ),
    );
  }
}
