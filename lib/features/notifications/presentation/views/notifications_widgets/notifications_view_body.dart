import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../view_model/notifications_cubit.dart';
import '../../view_model/notifications_states.dart';
import 'notifications_list.dart';
import 'notifications_read_filter.dart';
import 'notifications_shimmer.dart';

class NotificationsViewBody extends StatefulWidget {
  const NotificationsViewBody({super.key});

  @override
  State<NotificationsViewBody> createState() => _NotificationsViewBodyState();
}

class _NotificationsViewBodyState extends State<NotificationsViewBody> {
  @override
  void initState() {
    super.initState();
    // The cubit lives at the app root, so refetch whenever the data may be
    // out of date — otherwise a notification received while the app was in
    // the background would never show up here.
    final cubit = context.read<NotificationsCubit>();
    if (cubit.shouldRefreshOnOpen) cubit.getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<NotificationsCubit, NotificationsStates>(
        builder: (context, state) {
          final cubit = context.read<NotificationsCubit>();
          // A refresh or failed retry keeps the list already on screen.
          final hasData = cubit.notifications.isNotEmpty;
          final Widget? placeholder = switch (state) {
            NotificationsLoading() when !hasData =>
              const NotificationsShimmer(),
            NotificationsError(:final error) when !hasData => CustomErrorWidget(
              error: error,
              onTap: cubit.refresh,
            ),
            _ => null,
          };
          if (placeholder != null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 6.h),
                const NotificationsReadFilter(),
                SizedBox(height: 18.h),
                Expanded(child: placeholder),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cubit.unreadCount > 0) const _MarkAllReadButton(),
              SizedBox(height: 4.h),
              const NotificationsReadFilter(),
              SizedBox(height: 12.h),
              const Expanded(child: NotificationsList()),
            ],
          );
        },
      ),
    );
  }
}

class _MarkAllReadButton extends StatelessWidget {
  const _MarkAllReadButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton.icon(
        onPressed: context.read<NotificationsCubit>().markAllAsRead,
        icon: const Icon(
          Icons.done_all_rounded,
          size: 18,
          color: AppColors.mainColor,
        ),
        label: Text(
          context.tr(LocaleKeys.markAllAsRead),
          style: const TextStyle(
            color: AppColors.mainColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
