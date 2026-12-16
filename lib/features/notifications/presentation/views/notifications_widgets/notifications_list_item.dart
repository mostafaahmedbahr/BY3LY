import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../data/models/notifications_model.dart';
import '../../view_model/notifications_cubit.dart';

/// Notification row: bell chip (filled when unread), bold title, two-line
/// body preview and a short date/time. Tapping an unread row marks it read.
class NotificationsListItem extends StatelessWidget {
  const NotificationsListItem({super.key, required this.notification});

  final AppNotification notification;

  /// `dd/MM · HH:mm` in local time; the raw string when it can't be parsed.
  static String _formatDate(String? raw) {
    final trimmed = raw?.trim() ?? '';
    final parsed = DateTime.tryParse(trimmed)?.toLocal();
    if (parsed == null) return trimmed;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(parsed.day)}/${two(parsed.month)} · '
        '${two(parsed.hour)}:${two(parsed.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    return InkWell(
      onTap: () {
        if (unread) {
          context.read<NotificationsCubit>().markAsRead(notification.id);
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: unread
              ? AppColors.mainColor.withValues(alpha: 0.07)
              : context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unread
                ? AppColors.mainColor.withValues(alpha: 0.30)
                : context.colors.border,
            width: 1.2,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bell chip — green filled when unread, soft border when read.
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: unread
                    ? AppColors.mainColor
                    : AppColors.mainColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                unread
                    ? Icons.notifications_rounded
                    : Icons.notifications_outlined,
                size: 21,
                color: unread ? Colors.white : AppColors.mainColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: unread
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: context.colors.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (unread)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: AppColors.redColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: context.colors.surface,
                              width: 1.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.body ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: context.colors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatDate(notification.createdAt),
                    style: TextStyle(
                      fontSize: 10.5,
                      color: context.colors.textSecondary.withValues(
                        alpha: 0.85,
                      ),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
