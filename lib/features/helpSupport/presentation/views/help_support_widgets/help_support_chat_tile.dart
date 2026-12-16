import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/features/helpSupportChat/presentation/views/help_support_chat_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:page_transition/page_transition.dart';

import 'help_support_list_item_widget.dart';

/// "Chat" contact row with the live unread-replies badge.
class HelpSupportChatTile extends StatelessWidget {
  const HelpSupportChatTile({super.key});

  Future<void> _openChat(BuildContext context) async {
    // The support thread is account-scoped; visitors are asked to log in.
    if (!await GuestGuard.requireLogin(context)) return;
    if (!context.mounted) return;
    await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: const HelpSupportChatView(),
      ),
    );
    // Staff replies were marked as read inside the chat; sync the badge.
    if (context.mounted) context.read<SupportUnreadCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupportUnreadCubit, SupportUnreadStates>(
      builder: (context, _) => HelpSupportListItemWidget(
        icon: Icons.chat_bubble_rounded,
        iconColor: AppColors.secondColor,
        onTap: () => _openChat(context),
        title: context.tr(LocaleKeys.chat),
        subTitle: context.tr(LocaleKeys.speakWithUsDirectly),
        unreadCount: context.read<SupportUnreadCubit>().count,
      ),
    );
  }
}
