import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/my_ads_data_model.dart';
import '../../view_model/advertisements_cubit.dart';
import '../../view_model/advertisements_states.dart';
import 'ad_actions.dart';
import 'add_bundle_button.dart';
import 'ads_tabs.dart';
import 'my_ads_list_item.dart';
import 'my_ads_loading.dart';
import 'my_ads_search_field.dart';
import 'my_ads_states_views.dart';
import 'remaining_ads_banner.dart';

/// "My ads" page: packages button, remaining-ads banner, search, tabs and
/// the paginated list. The cubit is provided by `AdvertisementsView`.
class AdvertisementsViewBody extends StatefulWidget {
  const AdvertisementsViewBody({super.key});

  @override
  State<AdvertisementsViewBody> createState() => _AdvertisementsViewBodyState();
}

class _AdvertisementsViewBodyState extends State<AdvertisementsViewBody> {
  /// Start loading the next page this many pixels before the bottom.
  static const double _loadMoreThreshold = 300;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels <= _loadMoreThreshold) {
      context.read<AdvertisementsCubit>().fetchMyAds(loadMore: true);
    }
  }

  void _onActionResult(BuildContext context, AdvertisementsStates state) {
    AdActions.showResult(context, state);
    // Reload after a delete or status change so counters, statuses and
    // the remaining-ads banner reflect the server.
    if (state is DeleteAdSuccessState || state is PauseResumeAdSuccessState) {
      context.read<AdvertisementsCubit>().fetchMyAds();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdvertisementsCubit>();
    final paymentsEnabled = context.watch<ProfileCubit>().paymentsEnabled;
    return BlocConsumer<AdvertisementsCubit, AdvertisementsStates>(
      listenWhen: (_, state) => state is AdActionState,
      listener: _onActionResult,
      builder: (context, state) {
        final ads = cubit.visibleAds;
        return RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: cubit.fetchMyAds,
          child: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            children: [
              if (paymentsEnabled) ...[
                const AddBundleButton(),
                const SizedBox(height: 12),
              ],
              const RemainingAdsBanner(),
              const SizedBox(height: 16),
              const MyAdsSearchField(),
              const SizedBox(height: 16),
              const AdsTabs(),
              const SizedBox(height: 8),
              Text(
                '${context.tr(LocaleKeys.adsCountLabel)} (${ads.length})',
                style: TextStyle(
                  fontSize: 12,
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _buildContent(cubit, state, ads),
              if (cubit.isLoadingMore)
                const MyAdsLoadingMore()
              else if (state is MyAdsLoadMoreErrorState)
                MyAdsLoadMoreError(
                  error: state.error,
                  onRetry: () => cubit.fetchMyAds(loadMore: true),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(
    AdvertisementsCubit cubit,
    AdvertisementsStates state,
    List<Ads> ads,
  ) {
    if (state is MyAdsLoadingState) return const MyAdsLoading();
    if (ads.isEmpty) {
      if (state is MyAdsErrorState) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: CustomErrorWidget(error: state.error, onTap: cubit.fetchMyAds),
        );
      }
      return const MyAdsEmpty();
    }
    return Column(
      children: [
        for (final (index, ad) in ads.indexed) ...[
          if (index > 0) const SizedBox(height: 15),
          MyAdsListItem(key: ValueKey(ad.id), ad: ad),
        ],
      ],
    );
  }
}
