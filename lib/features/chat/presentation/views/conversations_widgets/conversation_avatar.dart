import 'package:by3ly/main_importants.dart';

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
              color: isUnread ? AppColors.accent : AppColors.border,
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
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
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
