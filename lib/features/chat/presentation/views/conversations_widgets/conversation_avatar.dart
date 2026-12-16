import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';

/// The other party's avatar with a small unread counter on its corner.
class ConversationAvatar extends StatelessWidget {
  const ConversationAvatar({
    super.key,
    required this.imageUrl,
    required this.unreadCount,
  });

  final String imageUrl;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final isUnread = unreadCount > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isUnread ? context.colors.accent : context.colors.border,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: CustomNetWorkImage(
              imageUrl: imageUrl,
              raduis: 28,
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (isUnread)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              height: 16,
              width: 16,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.surface, width: 2),
              ),
              child: Center(
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
