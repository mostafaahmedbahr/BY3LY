import 'package:flutter/material.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Opens a chat image full screen with pinch-to-zoom; a tap closes it.
void showChatImage(BuildContext context, String imageUrl) {
  if (imageUrl.isEmpty) return;
  showDialog<void>(
    context: context,
    barrierColor: Colors.black,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: () => Navigator.pop(dialogContext),
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (_, _) => const CustomLoading(),
            errorWidget: (_, _, _) =>
                const Icon(Icons.broken_image_outlined, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}
