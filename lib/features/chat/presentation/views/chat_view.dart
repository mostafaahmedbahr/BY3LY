import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/shared_widgets/image_source_sheet.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/chat_models.dart';
import '../view_model/chat_cubit.dart';
import '../view_model/chat_states.dart';
import 'chat_helpers.dart';
import 'chat_widgets/chat_app_bar.dart';
import 'chat_widgets/chat_input_bar.dart';
import 'chat_widgets/chat_messages_list.dart';
import 'chat_widgets/message_action_sheet.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  /// Message traffic is rendered by [ChatMessagesList]'s own BlocBuilder.
  /// Rebuilding the whole scaffold (app bar + input bar) on every incoming
  /// message is wasted work, so only states that actually change the scaffold
  /// are allowed through.
  static bool shouldRebuild(ChatStates previous, ChatStates current) {
    if (current is ChatConversationDeleting ||
        current is ChatConversationDeleted ||
        current is ChatConversationDeleteError) {
      return true; // toggles the app-bar progress bar
    }
    if (current is ChatMessageSending ||
        current is ChatImageSending ||
        current is ChatMessageSent ||
        current is ChatMessageSendError) {
      return true; // toggles the send buttons' busy state
    }
    // Defensive: hide the progress bar if the cubit leaves the deleting state
    // without emitting one of the terminal states above.
    if (previous is ChatConversationDeleting) return true;
    return false;
  }

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final cubit = context.read<ChatCubit>();
    cubit.init();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;

    final maxScrollExtent = position.maxScrollExtent;
    // When the messages fit on screen there is nothing older to reveal. Without
    // this guard the keyboard opening/closing triggers a load on every scroll
    // notification, which shows a repeated loading spinner.
    if (maxScrollExtent <= 0) return;

    // The list is reversed: the top (older messages) is maxScrollExtent.
    if (position.pixels < 20) return;
    if (position.pixels >= maxScrollExtent - 180) {
      context.read<ChatCubit>().loadOlderMessages();
    }
  }

  bool get _isNearBottom {
    if (!_scrollController.hasClients) return true;
    return _scrollController.position.pixels <= 90;
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendText() async {
    final cubit = context.read<ChatCubit>();
    final text = _controller.text;
    final sent = await cubit.sendText(text);
    // Only clear what was actually sent; text typed while the request was in
    // flight must stay in the field. Scrolling is handled by the listener.
    if (sent && mounted && _controller.text.trim() == text.trim()) {
      _controller.clear();
    }
  }

  Future<void> _pickAndSendImage() async {
    final source = await showImageSourceSheet(context);
    if (source == null || !mounted) return;

    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 88,
      maxWidth: 1600,
    );
    if (picked == null || !mounted) return;

    await context.read<ChatCubit>().sendImage(picked.path);
  }

  Future<void> _deleteMessage(ChatMessageModel message) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.tr(LocaleKeys.deleteMessage),
      message: context.tr(LocaleKeys.deleteMessageConfirm),
      confirmText: context.tr(LocaleKeys.delete),
    );
    if (!confirmed || !mounted) return;
    context.read<ChatCubit>().deleteMessage(message);
  }

  /// Shows a bottom sheet with actions for the long-pressed message.
  Future<void> _showMessageActions(ChatMessageModel message) async {
    await showMessageActionSheet(
      context: context,
      message: message,
      onCopy: () {
        Clipboard.setData(ClipboardData(text: message.body ?? '')).then((_) {
          if (!mounted) return;
          Toast.showSuccessToast(
            msg: context.tr(LocaleKeys.copiedToClipboard),
            context: context,
          );
        });
      },
      onDelete: () => _deleteMessage(message),
    );
  }

  Future<void> _deleteConversation() async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.tr(LocaleKeys.deleteConversation),
      message: context.tr(LocaleKeys.deleteConversationConfirm),
      confirmText: context.tr(LocaleKeys.delete),
    );
    if (!confirmed || !mounted) return;
    context.read<ChatCubit>().deleteConversation();
  }

  void _onStateChanged(BuildContext context, ChatStates state) {
    final error = switch (state) {
      ChatMessageSendError(:final message) ||
      ChatOlderMessagesError(:final message) ||
      ChatMessageDeleteError(:final message) ||
      ChatConversationDeleteError(:final message) => message,
      _ => null,
    };
    if (error != null) {
      Toast.showErrorToast(msg: chatErrorText(error), context: context);
      return;
    }

    if (state is ChatMessageDeleted) {
      Toast.showSuccessToast(
        msg: context.tr(LocaleKeys.messageDeleted),
        context: context,
      );
    } else if (state is ChatConversationDeleted) {
      Toast.showSuccessToast(
        msg: context.tr(LocaleKeys.conversationDeleted),
        context: context,
      );
      Navigator.of(context).pop(true);
    } else if (state is ChatReceivingNewMessages) {
      if (_isNearBottom) _scrollToBottom();
    } else if (state is ChatMessageSent) {
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatCubit, ChatStates>(
      buildWhen: ChatView.shouldRebuild,
      listener: _onStateChanged,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.colors.background,
          appBar: ChatAppBar(
            conversation: state.data.conversation,
            isDeletingConversation: state is ChatConversationDeleting,
            onDeleteConversation: _deleteConversation,
          ),
          body: Column(
            children: [
              Expanded(
                child: ChatMessagesList(
                  scrollController: _scrollController,
                  onMessageLongPress: _showMessageActions,
                ),
              ),
              ChatInputBar(
                controller: _controller,
                onSend: _sendText,
                onAttach: _pickAndSendImage,
                isSending: state.data.isSending,
                isSendingImage: state.data.isSendingImage,
              ),
            ],
          ),
        );
      },
    );
  }
}
