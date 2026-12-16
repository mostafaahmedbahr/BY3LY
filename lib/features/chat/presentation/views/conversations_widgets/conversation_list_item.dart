import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../data/models/chat_models.dart';
import '../chat_helpers.dart';
import 'conversation_avatar.dart';
import 'conversation_product_preview.dart';
import 'conversation_unread_badge.dart';

class ConversationListItem extends StatelessWidget {
  const ConversationListItem({
    super.key,
    required this.conversation,
    required this.onTap,
    required this.onDelete,
  });

  final ConversationModel conversation;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final otherUser = conversation.otherUser;
    final last = conversation.lastMessage;
    final product = conversation.product;
    final unreadCount = conversation.unreadCount ?? 0;
    final isUnread = unreadCount > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUnread
              ? context.colors.accent.withValues(alpha: 0.35)
              : context.colors.border.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          onLongPress: () => _confirmDelete(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ConversationAvatar(
                  imageUrl: otherUser?.image ?? '',
                  unreadCount: unreadCount,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              otherUser?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: isUnread
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                color: context.colors.text,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatChatDate(
                              last?.createdAt ?? conversation.updatedAt,
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: isUnread
                                  ? context.colors.accent
                                  : context.colors.textSecondary,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (last?.isMine == true) ...[
                            Icon(
                              Icons.done_all_rounded,
                              size: 13,
                              color: context.colors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              chatMessagePreview(last),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.35,
                                color: isUnread
                                    ? context.colors.text
                                    : context.colors.textSecondary,
                                fontWeight: isUnread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (isUnread)
                            ConversationUnreadBadge(count: unreadCount),
                        ],
                      ),
                      if (product != null) ...[
                        const SizedBox(height: 10),
                        ConversationProductPreview(product: product),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.tr(LocaleKeys.deleteConversation),
      message: context.tr(LocaleKeys.deleteConversationConfirm),
      confirmText: context.tr(LocaleKeys.delete),
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !context.mounted) return;
    onDelete();
  }
}
