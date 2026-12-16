import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';

import '../../view_model/chat_states.dart';
import '../../view_model/conversations_cubit.dart';
import '../chat_helpers.dart';
import 'conversation_list_item.dart';
import 'conversations_error_view.dart';
import 'conversations_loading_empty.dart';

class ConversationsViewBody extends StatefulWidget {
  const ConversationsViewBody({super.key});

  @override
  State<ConversationsViewBody> createState() => _ConversationsViewBodyState();
}

class _ConversationsViewBodyState extends State<ConversationsViewBody> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ConversationsCubit>();
    cubit.startPolling();
    cubit.getConversations();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConversationsCubit, ConversationsStates>(
      listener: (context, state) {
        if (state is ConversationDeleteError) {
          Toast.showErrorToast(
            msg: chatErrorText(state.message),
            context: context,
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<ConversationsCubit>();

        if (state is ConversationsLoading && cubit.conversations.isEmpty) {
          return const ConversationsLoadingShimmer();
        }

        if (state is ConversationsError && cubit.conversations.isEmpty) {
          return ConversationsErrorView(
            error: chatErrorText(state.message),
            onRetry: () => cubit.getConversations(),
          );
        }

        if (cubit.conversations.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => cubit.getConversations(),
            color: context.colors.accent,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 60), ConversationsEmpty()],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => cubit.refresh(silent: false),
          color: context.colors.accent,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 320 &&
                  cubit.hasMore &&
                  !cubit.isLoadingMore) {
                cubit.loadMore();
              }
              return false;
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount:
                  cubit.conversations.length + (cubit.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= cubit.conversations.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: context.colors.accent,
                        ),
                      ),
                    ),
                  );
                }
                final conversation = cubit.conversations[index];
                return ConversationListItem(
                  conversation: conversation,
                  onTap: () => _openChat(conversation.id),
                  onDelete: () => cubit.deleteConversation(conversation.id),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _openChat(int? conversationId) async {
    if (conversationId == null) return;
    final cubit = context.read<ConversationsCubit>();
    final conversation = cubit.conversations
        .where((item) => item.id == conversationId)
        .firstOrNull;
    if (conversation == null) return;
    cubit.markConversationReadLocally(conversationId);
    cubit.stopPolling();
    await context.pushNamed(Routes.chatView, arguments: conversation);
    if (!mounted) return;
    cubit.startPolling();
    cubit.refresh(silent: true);
  }
}
