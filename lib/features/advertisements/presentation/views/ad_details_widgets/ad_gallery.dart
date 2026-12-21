import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/shared_widgets/full_screen_gallery.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import '../advertisements_widgets/ad_status_widgets.dart';

/// Swipeable ad images with a status pill and page dots. Tapping opens the
/// fullscreen gallery at the current image.
class AdGallery extends StatefulWidget {
  const AdGallery({super.key, required this.images, this.isActive});

  final List<String> images;

  /// No status pill when null.
  final bool? isActive;

  @override
  State<AdGallery> createState() => _AdGalleryState();
}

class _AdGalleryState extends State<AdGallery> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Stack(
      children: [
        InkWell(
          onTap: () => FullScreenGallery.open(
            context,
            images: images,
            initialIndex: _pageIndex,
          ),
          child: SizedBox(
            height: 260,
            width: double.infinity,
            child: images.isEmpty
                ? const CustomNetWorkImage(
                    imageUrl: '',
                    raduis: 16,
                    fit: BoxFit.cover,
                  )
                : PageView.builder(
                    controller: _pageController,
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    itemBuilder: (context, i) => CustomNetWorkImage(
                      imageUrl: images[i],
                      raduis: 16,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
        if (widget.isActive case final isActive?)
          Positioned(
            top: 12,
            right: 12,
            child: AdStatusPill(isActive: isActive),
          ),
        if (images.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: _PageDots(count: images.length, current: _pageIndex),
          ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          Container(
            width: current == i ? 20 : 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: current == i
                  ? AppColors.mainColor
                  : Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
