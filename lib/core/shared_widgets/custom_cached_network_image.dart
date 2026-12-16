import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CustomNetWorkImage extends StatelessWidget {
  const CustomNetWorkImage({
    super.key,
    required this.imageUrl,
    required this.raduis,
    this.width,
    this.height,
    this.fit,
    this.errorWidget,
  });
  final String imageUrl;
  final double raduis;
  final double? height;
  final double? width;
  final BoxFit? fit;

  /// Shown when the image fails to load; defaults to an error icon.
  final Widget? errorWidget;
  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Bound the decoded bitmap to what is actually drawn on screen.
        // Only the memory cache is limited: the original stays in the disk
        // cache so the same URL isn't downloaded again at another size.
        double? bounded(double? value, bool hasMax, double max) {
          if (value != null && value.isFinite && value > 0) return value;
          if (hasMax && max.isFinite && max > 0) return max;
          return null;
        }

        final targetWidth = bounded(
          width,
          constraints.hasBoundedWidth,
          constraints.maxWidth,
        );
        final targetHeight = bounded(
          height,
          constraints.hasBoundedHeight,
          constraints.maxHeight,
        );

        // Bound only ONE axis: passing both memCacheWidth and memCacheHeight
        // decodes the bitmap to exactly that box, ignoring the image's own
        // aspect ratio, which stretches any image whose ratio differs from
        // the box. With one axis the other is derived from the image itself.
        // The box's longer side is used so a roughly square or same-shaped
        // image still has enough pixels for BoxFit.cover.
        final boundWidth =
            targetWidth != null &&
            (targetHeight == null || targetWidth >= targetHeight);
        final memCacheWidth = boundWidth
            ? (targetWidth * pixelRatio).round()
            : null;
        final memCacheHeight = !boundWidth && targetHeight != null
            ? (targetHeight * pixelRatio).round()
            : null;

        return ClipRRect(
          borderRadius: BorderRadius.circular(raduis),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            height: height ?? double.infinity,
            width: width ?? double.infinity,
            fit: fit ?? BoxFit.contain,
            memCacheWidth: memCacheWidth,
            memCacheHeight: memCacheHeight,
            placeholder: (context, url) =>
                SimmerLoading(height: height, width: width, raduis: raduis),
            errorWidget: (context, url, error) =>
                errorWidget ?? const Icon(Icons.error),
          ),
        );
      },
    );
  }
}
