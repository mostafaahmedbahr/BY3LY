import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/image_source_sheet.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/chat/presentation/views/chat_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:image_picker/image_picker.dart';

import '../view_model/help_support_chat_cubit.dart';
import '../view_model/help_support_chat_states.dart';
import 'help_support_chat_widgets/help_support_chat_view_body.dart';
import 'help_support_chat_widgets/support_chat_app_bar.dart';

class HelpSupportChatView extends StatefulWidget {
  const HelpSupportChatView({super.key});

  @override
  State<HelpSupportChatView> createState() => _HelpSupportChatViewState();
}

class _HelpSupportChatViewState extends State<HelpSupportChatView> {
  /// How close (px) to the oldest message before the next page is fetched.
  static const double _loadOlderThreshold = 180;

  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();

  HelpSupportChatCubit get _cubit => context.read<HelpSupportChatCubit>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (GuestGuard.isGuest) {
      // Support replies are account-scoped; ask visitors to log in first.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final ok = await GuestGuard.requireLogin(context);
        if (!ok && mounted) Navigator.maybePop(context);
      });
      return;
    }
    _cubit.init();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // When the messages fit on screen there is nothing older to reveal.
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      return;
    }
    // The list is reversed: the top (older messages) is maxScrollExtent.
    if (position.pixels >= position.maxScrollExtent - _loadOlderThreshold) {
      _cubit.loadOlderMessages();
    }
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
    final text = _controller.text;
    final sent = await _cubit.sendText(text);
    if (!sent || !mounted) return;
    // Only clear what was actually sent; text typed while the request was in
    // flight must stay in the field.
    if (_controller.text.trim() == text.trim()) _controller.clear();
    _scrollToBottom();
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

    final sent = await _cubit.sendImage(picked.path);
    if (sent && mounted) _scrollToBottom();
  }

  void _onStateChanged(BuildContext context, HelpSupportChatStates state) {
    switch (state) {
      case SupportChatMessageSendError(:final message) ||
          SupportChatOlderMessagesError(:final message):
        Toast.showErrorToast(msg: chatErrorText(message), context: context);
      case SupportChatReceivingNewMessages() || SupportChatMessageSent():
        _scrollToBottom();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: const SupportChatAppBar(),
      body: BlocListener<HelpSupportChatCubit, HelpSupportChatStates>(
        listener: _onStateChanged,
        child: HelpSupportChatViewBody(
          scrollController: _scrollController,
          controller: _controller,
          onAttach: _pickAndSendImage,
          onSend: _sendText,
        ),
      ),
    );
  }
}
