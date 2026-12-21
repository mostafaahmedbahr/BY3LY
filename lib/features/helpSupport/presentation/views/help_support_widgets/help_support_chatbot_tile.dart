import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/chatbot/presentation/views/chatbot_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import 'help_support_list_item_widget.dart';

/// Opens the assistant; visitors are asked to log in first.
class HelpSupportChatbotTile extends StatelessWidget {
  const HelpSupportChatbotTile({super.key});

  Future<void> _open(BuildContext context) async {
    if (!await GuestGuard.requireLogin(context)) return;
    if (!context.mounted) return;
    Navigator.push(
      context,
      PageTransition(type: PageTransitionType.fade, child: const ChatbotView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HelpSupportListItemWidget(
      icon: Icons.smart_toy_rounded,
      iconColor: AppColors.mainColor,
      title: context.tr(LocaleKeys.chatbot),
      subTitle: context.tr(LocaleKeys.chatbotSubtitle),
      onTap: () => _open(context),
    );
  }
}
