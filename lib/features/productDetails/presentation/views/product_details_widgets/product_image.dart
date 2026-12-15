import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/shared_widgets/full_screen_gallery.dart';
import 'package:flutter/material.dart';

import 'compare_toggle_button.dart';

/// The hero image; tapping it opens the full-screen gallery. Carries the
/// compare toggle in its corner.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.productId,
    this.images = const [],
    this.initialIndex = 0,
  });

  final String imageUrl;
  final int productId;

  /// All gallery urls (falls back to [imageUrl] when empty).
  final List<String> images;
  final int initialIndex;

  static const double _height = 300;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          InkWell(
            onTap: () => FullScreenGallery.open(
              context,
              images: images.isNotEmpty ? images : [imageUrl],
              initialIndex: initialIndex,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomNetWorkImage(
                  height: _height,
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  raduis: 0,
                ),
                // Bottom scrim so the compare pill stays readable.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.35),
                        ],
                        stops: const [0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: CompareToggleButton(productId: productId),
          ),
        ],
      ),
    );
  }
}
