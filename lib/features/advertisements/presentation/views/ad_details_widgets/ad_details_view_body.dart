import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/my_ads_data_model.dart';
import '../../view_model/advertisements_cubit.dart';
import '../../view_model/advertisements_states.dart';
import '../advertisements_widgets/ad_action_buttons.dart';
import '../advertisements_widgets/ad_actions.dart';
import '../advertisements_widgets/ad_stats_strip.dart';
import 'ad_description_card.dart';
import 'ad_details_header.dart';
import 'ad_gallery.dart';

/// Details of one of the seller's ads with edit / pause / delete actions.
///
/// Any successful action pops the page with `true` so the "my ads" list
/// reloads from the server.
class AdDetailsViewBody extends StatelessWidget {
  const AdDetailsViewBody({super.key, required this.ad});

  final Ads ad;

  void _onActionResult(BuildContext context, AdvertisementsStates state) {
    if (state is PauseResumeAdSuccessState) ad.isPaused = state.isPaused;
    AdActions.showResult(context, state);
    if (state is DeleteAdSuccessState || state is PauseResumeAdSuccessState) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final description = ad.displayDescription;
    return BlocListener<AdvertisementsCubit, AdvertisementsStates>(
      listenWhen: (_, state) => state is AdActionState && state.adId == ad.id,
      listener: _onActionResult,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AdGallery(images: ad.galleryUrls, isActive: ad.isActive),
          const SizedBox(height: 14),
          AdDetailsHeader(ad: ad),
          const SizedBox(height: 14),
          AdStatsStrip.forAd(ad),
          const SizedBox(height: 14),
          if (description.trim().isNotEmpty) ...[
            AdDescriptionCard(description: description),
            const SizedBox(height: 14),
          ],
          // Full width: it changes the ad's visibility, unlike edit/delete.
          SizedBox(
            width: double.infinity,
            child: AdPauseToggleButton(
              ad: ad,
              onChanged: () => Navigator.pop(context, true),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AdEditButton(
                  ad: ad,
                  onSaved: () => Navigator.pop(context, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: AdDeleteButton(ad: ad)),
            ],
          ),
        ],
      ),
    );
  }
}
