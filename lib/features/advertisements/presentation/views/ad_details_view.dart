import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/my_ads_data_model.dart';
import '../../data/repos/advertisements_repos_imple.dart';
import '../view_model/advertisements_cubit.dart';
import 'ad_details_widgets/ad_details_view_body.dart';

/// Pops with `true` when the ad was edited, paused/resumed or deleted.
class AdDetailsView extends StatelessWidget {
  const AdDetailsView({super.key, required this.ad});

  final Ads ad;

  @override
  Widget build(BuildContext context) {
    // Own provider: a pushed route can't see AdvertisementsView's cubit.
    return BlocProvider(
      create: (_) => AdvertisementsCubit(getIt.get<AdvertisementsRepoImpl>()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          shadowColor: AppColors.mainColor,
          surfaceTintColor: AppColors.mainColor,
          title: Text(
            ad.name ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: AdDetailsViewBody(ad: ad),
      ),
    );
  }
}
