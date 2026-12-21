import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/container_search_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/features/seeAllBestView/presentation/views/see_all_best_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../view_model/home_cubit.dart';
import '../../view_model/home_states.dart';
import '../all_products_view.dart';
import 'banner_to_login.dart';
import 'categories_list.dart';
import 'home_ads_strip.dart';
import 'home_banner_slider.dart';
import 'home_loading_widget.dart';
import 'home_products_section.dart';
import 'home_wanted_section.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) =>
          prev.homeModel != curr.homeModel ||
          prev.homeStatus != curr.homeStatus,
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        // Decide on the data, not on a single loading state: getHome() and
        // getBanners() run in parallel and the last emitted state wins, so
        // checking one state would let an empty page flash with no shimmer.
        final data = state.data;
        if (data == null) {
          return state.homeStatus == HomeStatus.failure
              ? CustomErrorWidget(
                  error: state.homeError ?? "",
                  onTap: cubit.loadAll,
                )
              : const HomeLoadingWidget();
        }
        final categories = data.categories ?? [];
        final bestView = data.bestView ?? [];
        final latest = data.latest ?? [];
        final ads = data.ads ?? [];
        return RefreshIndicator(
          color: context.colors.accent,
          backgroundColor: context.colors.surface,
          onRefresh: cubit.loadAll,
          child: CustomScrollView(
            // Always allow the drag, even when the content fits on screen.
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: HomeBannerSlider()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 10.h,
                    horizontal: 20.w,
                  ),
                  child: const ContainerSearchWidget(),
                ),
              ),
              SliverToBoxAdapter(child: CategoriesList(categories: categories)),
              const SliverToBoxAdapter(child: BannerToLogin()),
              SliverToBoxAdapter(child: Gap(10.h)),
              if (bestView.isNotEmpty)
                HomeProductsSection(
                  title: context.tr(LocaleKeys.bestView),
                  products: bestView,
                  seeAllPage: () => const SeeAllBestView(),
                ),
              SliverToBoxAdapter(
                child: HomeWantedSection(wanted: data.wanted ?? []),
              ),
              if (latest.isNotEmpty)
                HomeProductsSection(
                  title: context.tr(LocaleKeys.latest),
                  products: latest,
                  seeAllPage: () => AllProductsView.latest(latest: latest),
                ),
              if (ads.isNotEmpty)
                SliverToBoxAdapter(child: HomeAdsStrip(ads: ads)),
            ],
          ),
        );
      },
    );
  }
}
