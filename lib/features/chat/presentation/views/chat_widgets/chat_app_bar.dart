import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../data/models/chat_models.dart';

/// App bar of the chat screen: the other party, the ad title and a menu
/// with the delete-conversation action.
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    required this.conversation,
    required this.isDeletingConversation,
    required this.onDeleteConversation,
  });

  final ConversationModel conversation;
  final bool isDeletingConversation;
  final VoidCallback onDeleteConversation;

  static const double _progressHeight = 3;

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight + (isDeletingConversation ? _progressHeight : 0),
  );

  @override
  Widget build(BuildContext context) {
    final otherUser = conversation.otherUser;
    final productName = conversation.product?.name;

    return AppBar(
      backgroundColor: context.colors.surface,
      surfaceTintColor: AppColors.mainColor,
      shadowColor: AppColors.mainColor,
      bottom: isDeletingConversation
          ? PreferredSize(
              preferredSize: const Size.fromHeight(_progressHeight),
              child: LinearProgressIndicator(
                minHeight: _progressHeight,
                color: context.colors.accent,
                backgroundColor: context.colors.border,
              ),
            )
          : null,
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.surfaceVariant,
              border: Border.all(color: context.colors.border),
            ),
            child: CustomNetWorkImage(
              imageUrl: otherUser?.image ?? '',
              raduis: 50,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  otherUser?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: context.colors.text,
                  ),
                ),
                if (productName != null)
                  Text(
                    productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: context.colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        PopupMenuButton<String>(
          enabled: !isDeletingConversation,
          color: context.colors.surface,
          icon: Icon(Icons.more_vert_rounded, color: context.colors.text),
          onSelected: (_) => onDeleteConversation(),
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.redColor,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    context.tr(LocaleKeys.deleteConversation),
                    style: TextStyle(color: context.colors.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
