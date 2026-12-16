import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/my_ads_data_model.dart';
import '../view_model/advertisements_cubit.dart';
import 'ad_details_widgets/ad_details_view_body.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos.dart';

/// Pops with `true` when the ad was edited, paused/resumed or deleted.
class AdDetailsView extends StatelessWidget {
  const AdDetailsView({super.key, required this.ad});

  final Ads ad;

  @override
  Widget build(BuildContext context) {
    // Own provider: a pushed route can't see AdvertisementsView's cubit.
    return BlocProvider(
      create: (_) => AdvertisementsCubit(getIt.get<AdvertisementsRepo>()),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: AppBar(
          backgroundColor: context.colors.surface,
          shadowColor: AppColors.mainColor,
          surfaceTintColor: AppColors.mainColor,
          title: Text(
            ad.name ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.colors.text,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: AdDetailsViewBody(ad: ad),
      ),
    );
  }
}
