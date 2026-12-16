import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Round notifications bell with the live unread badge.
class HomeNotificationsButton extends StatelessWidget {
  const HomeNotificationsButton({super.key});

  Future<void> _openNotifications(BuildContext context) async {
    if (!await GuestGuard.requireLogin(context)) return;
    if (!context.mounted) return;
    context.pushNamed(Routes.notificationsView);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 12.w),
      child: Center(
        child: Material(
          color: context.colors.surfaceVariant,
          shape: const CircleBorder(),
          elevation: 2,
          shadowColor: context.colors.accent.withValues(alpha: 0.10),
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: context.colors.accent.withValues(alpha: 0.08),
            highlightColor: context.colors.accent.withValues(alpha: 0.04),
            onTap: () => _openNotifications(context),
            child: SizedBox(
              width: 46.w,
              height: 46.w,
              child: BlocBuilder<NotificationsCubit, NotificationsStates>(
                builder: (context, _) {
                  final unread = context.read<NotificationsCubit>().unreadCount;
                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.notifications_outlined,
                        size: 24.sp,
                        color: context.colors.accent,
                      ),
                      if (unread > 0)
                        PositionedDirectional(
                          top: 5,
                          end: 5,
                          child: _UnreadBadge(count: unread),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 17.w, minHeight: 17.w),
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      decoration: BoxDecoration(
        color: AppColors.redColor,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.surfaceVariant, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.redColor.withValues(alpha: 0.20),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: Colors.white,
          fontSize: 8.sp,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
