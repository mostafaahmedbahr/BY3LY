import 'package:by3ly/core/utils/app_theme/app_theme_extension.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/features/chat/presentation/views/chat_helpers.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/help_support_chat_cubit.dart';
import '../../view_model/help_support_chat_states.dart';
import 'support_chat_empty.dart';
import 'support_chat_input_bar.dart';
import 'support_chat_loading.dart';
import 'support_image.dart';
import 'support_message_bubble.dart';

class HelpSupportChatViewBody extends StatelessWidget {
  const HelpSupportChatViewBody({
    super.key,
    required this.scrollController,
    required this.controller,
    required this.onAttach,
    required this.onSend,
  });

  final ScrollController scrollController;
  final TextEditingController controller;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  /// Soft tinted chat background — warmer than a flat scaffold, in both
  /// themes.
  static Color _background(BuildContext context) => context.isDarkMode
      ? AppColors.darkBackgroundColor
      : const Color(0xFFF3F7F4);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpSupportChatCubit, HelpSupportChatStates>(
      builder: (context, state) {
        final cubit = context.read<HelpSupportChatCubit>();
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: Container(
            decoration: BoxDecoration(
              color: _background(context),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: CustomPaint(
              painter: _DotTexturePainter(
                dotColor: context.isDarkMode
                    ? Colors.white
                    : AppColors.mainColor,
              ),
              child: Column(
                children: [
                  Expanded(child: _content(cubit, state)),
                  SupportChatInputBar(
                    controller: controller,
                    onSend: onSend,
                    onAttach: onAttach,
                    isSending: cubit.isSending,
                    isSendingImage: cubit.isSendingImage,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _content(HelpSupportChatCubit cubit, HelpSupportChatStates state) {
    if (cubit.messages.isNotEmpty) {
      return _MessagesList(
        scrollController: scrollController,
        showOlderLoader:
            state is SupportChatLoadingOlderMessages && cubit.isLoadingOlder,
      );
    }
    return switch (state) {
      HelpSupportChatInitState() ||
      SupportChatMessagesLoading() => const SupportChatLoading(),
      SupportChatMessagesError(:final message) => CustomErrorWidget(
        error: chatErrorText(message),
        onTap: cubit.loadMessages,
      ),
      _ => const SupportChatEmpty(),
    };
  }
}

/// Faint dot texture painted behind the conversation.
class _DotTexturePainter extends CustomPainter {
  const _DotTexturePainter({required this.dotColor});

  static const _spacing = 30.0;

  /// Base dot color for the active theme (drawn at 5% opacity).
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor.withValues(alpha: 0.05);
    for (var y = _spacing / 2; y < size.height; y += _spacing) {
      for (var x = _spacing / 2; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), 1.4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotTexturePainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}

class _MessagesList extends StatelessWidget {
  const _MessagesList({
    required this.scrollController,
    required this.showOlderLoader,
  });

  final ScrollController scrollController;
  final bool showOlderLoader;

  @override
  Widget build(BuildContext context) {
    final messages = context.read<HelpSupportChatCubit>().messages;
    return ListView.builder(
      reverse: true,
      controller: scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      itemCount: messages.length + (showOlderLoader ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= messages.length) return const _OlderMessagesLoader();
        final message = messages[index];
        return SupportMessageBubble(
          // Stable identity: prevents the reversed list from reusing a
          // bubble element for a different message when new ones arrive.
          key: ValueKey(message.id ?? 'index_$index'),
          message: message,
          onImageTap: message.isImage
              ? () => showSupportImage(context, message.image)
              : null,
        );
      },
    );
  }
}

class _OlderMessagesLoader extends StatelessWidget {
  const _OlderMessagesLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      ),
    );
  }
}
