import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../data/models/chat_models.dart';
import '../../data/repos/chat_repository.dart';
import 'chat_rules.dart';
import 'chat_states.dart';
import 'chat_unread_cubit.dart';

class ChatCubit extends Cubit<ChatStates> with WidgetsBindingObserver {
  ChatCubit(
    this._repository,
    this._unreadCubit, {
    required ConversationModel conversation,
  }) : super(ChatInitState(ChatData(conversation: conversation)));

  final ChatRepository _repository;
  final ChatUnreadCubit _unreadCubit;

  static const int _pageSize = 30;
  static String get _genericError => LocaleKeys.errorUnexpected.tr();

  // Request bookkeeping only; nothing here is rendered, so it stays out of
  // the state.
  bool _isFetchingMessages = false;
  bool _isPollingRequest = false;
  bool _isMarkingRead = false;
  bool _started = false;
  Timer? _pollTimer;

  ChatData get _data => state.data;
  int get _conversationId => _data.conversation.id!;

  Future<void> init() async {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    await loadMessages();
    _startPolling();
  }

  /// Puts messages in the state without a request. Tests only.
  @visibleForTesting
  void seedMessages(
    List<ChatMessageModel> messages, {
    ConversationModel? conversation,
  }) => emit(
    ChatMessagesSuccess(
      _data.copyWith(messages: messages, conversation: conversation),
    ),
  );

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startPolling();
      poll();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      _stopPolling();
    }
  }

  void _startPolling() {
    _stopPolling();
    _pollTimer = Timer.periodic(const Duration(minutes: 1), (_) => poll());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Loads the newest page of messages.
  ///
  /// [silent] is used by the polling loop: it must never show the full-screen
  /// loader or rebuild the list when nothing changed, otherwise an empty chat
  /// flashes a spinner every few seconds while the user is typing.
  Future<void> loadMessages({bool silent = false}) async {
    if (_isFetchingMessages) return;
    _isFetchingMessages = true;
    if (!silent && _data.messages.isEmpty) emit(ChatMessagesLoading(_data));

    final result = await _repository.getMessages(
      conversationId: _conversationId,
      page: 1,
      perPage: _pageSize,
    );
    if (isClosed) return;
    _isFetchingMessages = false;

    result.fold(
      (failure) {
        if (!silent && _data.messages.isEmpty) {
          emit(ChatMessagesError(_data, failure.errMessage));
        } else {
          logWarning('ChatCubit load failed: ${failure.errMessage}');
        }
      },
      (data) {
        if (data.status != true || data.data == null) {
          final message = data.message ?? _genericError;
          if (!silent && _data.messages.isEmpty) {
            emit(ChatMessagesError(_data, message));
          }
          return;
        }
        final loaded = ChatRules.sortedMessagesDesc(
          data.data!.messages ?? const [],
        );
        final changed = !ChatRules.sameMessageIds(_data.messages, loaded);

        // Also replace a visible error screen once a silent retry succeeds.
        final shouldEmit = !silent || changed || state is ChatMessagesError;
        if (shouldEmit) {
          emit(
            ChatMessagesSuccess(
              _data.copyWith(
                messages: loaded,
                hasMoreOlder: ChatRules.hasMoreOlder(
                  loaded,
                  data.data!.pagination?.total,
                  _pageSize,
                ),
              ),
            ),
          );
        }
        // Opening the chat always marks it read and syncs the global badge.
        // On silent polls only do it when something new actually arrived.
        if (!silent || changed) markRead();
      },
    );
  }

  Future<void> loadOlderMessages() async {
    if (_data.isLoadingOlder || !_data.hasMoreOlder || _data.messages.isEmpty) {
      return;
    }
    final oldestId = _data.messages.last.id;
    if (oldestId == null) return;

    emit(ChatLoadingOlderMessages(_data.copyWith(isLoadingOlder: true)));

    final result = await _repository.getMessages(
      conversationId: _conversationId,
      beforeId: oldestId,
      page: 1,
      perPage: _pageSize,
    );
    if (isClosed) return;
    final base = _data.copyWith(isLoadingOlder: false);

    result.fold(
      (failure) => emit(ChatOlderMessagesError(base, failure.errMessage)),
      (data) {
        if (data.status != true || data.data == null) {
          emit(ChatOlderMessagesError(base, data.message ?? _genericError));
          return;
        }
        final older = ChatRules.sortedMessagesDesc(
          data.data!.messages ?? const [],
        );
        // An empty page, or one with nothing we do not already have, means
        // there is nothing older: stop asking instead of requesting the same
        // page on every scroll.
        final newOnes = ChatRules.filterNewMessages(older, base.messages);
        if (newOnes.isEmpty) {
          emit(ChatMessagesSuccess(base.copyWith(hasMoreOlder: false)));
          return;
        }
        final merged = [...base.messages, ...newOnes]
          ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
        emit(
          ChatMessagesSuccess(
            base.copyWith(
              messages: merged,
              hasMoreOlder: ChatRules.hasMoreOlder(
                merged,
                data.data!.pagination?.total,
                _pageSize,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> poll() async {
    if (!_started || _isPollingRequest || isClosed) return;
    // Never race a message the user is currently sending.
    if (_data.isSending || _data.isSendingImage) return;

    final newestId = _data.messages.isEmpty ? null : _data.messages.first.id;

    if (newestId == null) {
      // Nothing loaded yet (or an empty conversation): refresh silently so the
      // chat does not show a loading spinner every polling cycle.
      await loadMessages(silent: true);
      return;
    }

    _isPollingRequest = true;
    final result = await _repository.getMessages(
      conversationId: _conversationId,
      afterId: newestId,
      page: 1,
      perPage: _pageSize,
    );
    if (isClosed) return;
    _isPollingRequest = false;

    result.fold(
      (failure) => logWarning('ChatCubit poll failed: ${failure.errMessage}'),
      (data) {
        if (data.status != true || data.data == null) return;
        final incoming = ChatRules.filterNewMessages(
          ChatRules.sortedMessagesDesc(data.data!.messages ?? const []),
          _data.messages,
        );
        if (incoming.isEmpty) return;

        emit(
          ChatReceivingNewMessages(
            _data.copyWith(
              messages: [...incoming, ..._data.messages],
              conversation: _data.conversation.copyWith(
                lastMessage: incoming.first,
                updatedAt: incoming.first.createdAt,
              ),
            ),
            incoming,
          ),
        );
        final hasIncomingFromOther = incoming.any(
          (m) => m.isMine != true && m.isDeleted != true,
        );
        if (hasIncomingFromOther) markRead();
      },
    );
  }

  Future<void> markRead() async {
    if (_isMarkingRead || isClosed) return;
    _isMarkingRead = true;
    try {
      final result = await _repository.markConversationRead(
        conversationId: _conversationId,
      );
      if (isClosed) return;
      result.fold(
        (failure) =>
            logWarning('ChatCubit markRead failed: ${failure.errMessage}'),
        (data) {
          if (data.unreadCount != null) {
            _unreadCubit.setCount(data.unreadCount!);
          }
          emit(
            ChatMarkedRead(
              _data.copyWith(
                messages: ChatRules.markAllMessagesRead(_data.messages),
                conversation: _data.conversation.copyWith(unreadCount: 0),
              ),
              _unreadCubit.count,
            ),
          );
        },
      );
    } finally {
      _isMarkingRead = false;
    }
  }

  Future<bool> sendText(String text) async {
    final body = text.trim();
    if (body.isEmpty || _data.isSending) return false;
    emit(ChatMessageSending(_data.copyWith(isSending: true)));

    final result = await _repository.sendTextMessage(
      conversationId: _conversationId,
      body: body,
    );
    if (isClosed) return false;
    return _handleSendResult(result, _data.copyWith(isSending: false));
  }

  Future<bool> sendImage(String imagePath) async {
    if (_data.isSendingImage) return false;

    if (!ChatRules.isAllowedImageExtension(imagePath)) {
      emit(ChatMessageSendError(_data, 'unsupportedImageType'));
      return false;
    }

    if (!await ChatRules.validateImageFile(imagePath)) {
      if (!isClosed) emit(ChatMessageSendError(_data, 'imageTooLarge'));
      return false;
    }
    if (isClosed) return false;

    emit(ChatImageSending(_data.copyWith(isSendingImage: true)));

    final result = await _repository.sendImageMessage(
      conversationId: _conversationId,
      imagePath: imagePath,
    );
    if (isClosed) return false;
    return _handleSendResult(result, _data.copyWith(isSendingImage: false));
  }

  /// [base] is the current data with the sending flag already cleared.
  bool _handleSendResult(
    Either<Failure, SendMessageResponse> result,
    ChatData base,
  ) {
    return result.fold(
      (failure) {
        emit(ChatMessageSendError(base, failure.errMessage));
        return false;
      },
      (data) {
        final message = data.chatMessage;
        if (data.status != true || message == null) {
          emit(ChatMessageSendError(base, data.message ?? _genericError));
          return false;
        }
        emit(ChatMessageSent(_withSentMessage(base, message), message));
        return true;
      },
    );
  }

  Future<void> deleteMessage(ChatMessageModel message) async {
    final messageId = message.id;
    if (messageId == null) return;
    emit(ChatMessageDeleting(_data, messageId));

    final result = await _repository.deleteMessage(
      conversationId: _conversationId,
      messageId: messageId,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(ChatMessageDeleteError(_data, failure.errMessage)),
      (data) {
        if (data.status != true) {
          emit(ChatMessageDeleteError(_data, data.message ?? _genericError));
          return;
        }
        final messages = [..._data.messages];
        var conversation = _data.conversation;
        final index = messages.indexWhere((m) => m.id == messageId);
        if (index != -1) {
          messages[index] = data.chatMessage ?? messages[index].asDeleted();
          if (conversation.lastMessage?.id == messageId) {
            conversation = conversation.copyWith(lastMessage: messages[index]);
          }
        }
        emit(
          ChatMessageDeleted(
            _data.copyWith(messages: messages, conversation: conversation),
            messageId,
          ),
        );
      },
    );
  }

  Future<void> deleteConversation() async {
    emit(ChatConversationDeleting(_data));
    final result = await _repository.deleteConversation(
      conversationId: _conversationId,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(ChatConversationDeleteError(_data, failure.errMessage)),
      (data) {
        if (data.status != true) {
          emit(
            ChatConversationDeleteError(_data, data.message ?? _genericError),
          );
          return;
        }
        if (data.unreadCount != null) {
          _unreadCubit.setCount(data.unreadCount!);
        }
        emit(ChatConversationDeleted(_data));
      },
    );
  }

  ChatData _withSentMessage(ChatData base, ChatMessageModel message) {
    if (message.id != null && base.messages.any((m) => m.id == message.id)) {
      return base;
    }
    return base.copyWith(
      messages: [message, ...base.messages],
      conversation: base.conversation.copyWith(
        lastMessage: message,
        updatedAt: message.createdAt,
      ),
    );
  }

  @override
  Future<void> close() async {
    _stopPolling();
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}
