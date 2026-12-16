import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../view_model/home_cubit.dart';
import '../../view_model/home_states.dart';
import 'home_banner_card.dart';

/// Home banners carousel shown above the search, powered by the getBanners
/// endpoint. Banner failures never break the home screen: it just hides.
class HomeBannerSlider extends StatefulWidget {
  const HomeBannerSlider({super.key});

  @override
  State<HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<HomeBannerSlider> {
  int _activeIndex = 0;
  final CarouselSliderController _controller = CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) =>
          prev.banners != curr.banners ||
          prev.bannersStatus != curr.bannersStatus,
      builder: (context, state) {
        final banners = state.banners;
        if (banners.isEmpty) {
          return state.bannersStatus == HomeStatus.loading
              ? const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: SimmerLoading(height: 170, raduis: 20),
                )
              : const SizedBox.shrink();
        }

        final single = banners.length == 1;
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CarouselSlider.builder(
                carouselController: _controller,
                itemCount: banners.length,
                itemBuilder: (context, index, _) =>
                    HomeBannerCard(banner: banners[index]),
                options: CarouselOptions(
                  height: 185,
                  viewportFraction: 0.9,
                  autoPlay: !single,
                  enableInfiniteScroll: !single,
                  autoPlayInterval: const Duration(seconds: 4),
                  enlargeCenterPage: true,
                  enlargeFactor: 0.12,
                  onPageChanged: (index, _) =>
                      setState(() => _activeIndex = index),
                ),
              ),
              if (!single) ...[
                const SizedBox(height: 12),
                _SliderIndicator(
                  activeIndex: _activeIndex,
                  count: banners.length,
                  onDotClicked: _controller.animateToPage,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Worm dots + "01 / 05" counter under the carousel.
class _SliderIndicator extends StatelessWidget {
  const _SliderIndicator({
    required this.activeIndex,
    required this.count,
    required this.onDotClicked,
  });

  final int activeIndex;
  final int count;
  final ValueChanged<int> onDotClicked;

  static String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSmoothIndicator(
              activeIndex: activeIndex,
              count: count,
              effect: WormEffect(
                dotWidth: 8,
                dotHeight: 8,
                spacing: 6,
                activeDotColor: AppColors.mainColor,
                dotColor: AppColors.mainColor.withValues(alpha: 0.2),
              ),
              onDotClicked: onDotClicked,
            ),
          ),
          Text(
            '${_pad(activeIndex + 1)} / ${_pad(count)}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.mainColor,
            ),
          ),
        ],
      ),
    );
  }
}
