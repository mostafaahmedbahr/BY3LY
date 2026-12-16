import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:flutter/material.dart';

import 'notifications_widgets/notifications_app_bar.dart';
import 'notifications_widgets/notifications_view_body.dart';

/// NotificationsCubit is provided at the app root (it also feeds the Home
/// badge), so this screen needs no provider of its own.
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestGuard.isGuest;
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: NotificationsAppBar(showActions: !isGuest),
      body: isGuest ? const GuestPlaceholder() : const NotificationsViewBody(),
    );
  }
}
