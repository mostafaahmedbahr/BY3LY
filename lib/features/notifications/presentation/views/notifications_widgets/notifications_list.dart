import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/shared_widgets/no_data_widget.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/notifications_model.dart';
import '../../view_model/notifications_cubit.dart';
import '../../view_model/notifications_states.dart';
import 'notifications_list_item.dart';
import 'notifications_pagination_footer.dart';

/// Filtered notifications with pull-to-refresh, swipe-to-delete and
/// infinite scroll.
class NotificationsList extends StatelessWidget {
  const NotificationsList({super.key});

  /// Distance from the bottom (px) at which the next page is requested.
  static const _loadMoreThreshold = 300.0;

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter <= _loadMoreThreshold) {
      context.read<NotificationsCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsStates>(
      builder: (context, state) {
        final cubit = context.read<NotificationsCubit>();
        final items = cubit.filteredNotifications;
        final showFooter =
            cubit.isLoadingMore || state is NotificationsLoadMoreError;

        if (items.isEmpty && !showFooter) {
          return NoDataWidget(
            image: 'assets/images/Validation.svg',
            text: context.tr(LocaleKeys.noNotificationsOfThisType),
          );
        }

        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(context, n),
            child: ListView.separated(
              itemCount: items.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) => const CustomSizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index < items.length) {
                  return _DismissibleNotification(notification: items[index]);
                }
                return NotificationsPaginationFooter(
                  hasError: state is NotificationsLoadMoreError,
                  onRetry: cubit.loadMore,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Swipe end-to-start to delete, after a confirmation dialog.
class _DismissibleNotification extends StatelessWidget {
  const _DismissibleNotification({required this.notification});

  final AppNotification notification;

  Future<bool> _confirmDelete(BuildContext context) async {
    final id = notification.id;
    if (id == null) return false;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.tr(LocaleKeys.deleteNotification),
      message: context.tr(LocaleKeys.deleteNotificationConfirm),
    );
    if (confirmed && context.mounted) {
      context.read<NotificationsCubit>().deleteNotification(id);
    }
    // The cubit removes the item itself; letting Dismissible remove it too
    // would break the rollback when the delete fails.
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(
        'notif_${notification.id ?? identityHashCode(notification)}'
        '_${notification.createdAt ?? ''}',
      ),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.redColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      child: NotificationsListItem(notification: notification),
    );
  }
}
