import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/shared_cubits/session_scoped.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/support_models.dart';
import '../../data/repos/support_chat_repository.dart';
import 'help_support_chat_states.dart';
import 'support_chat_rules.dart';
import 'support_unread_cubit.dart';

class HelpSupportChatCubit extends Cubit<HelpSupportChatStates>
    with WidgetsBindingObserver, SessionScoped<HelpSupportChatStates> {
  HelpSupportChatCubit(this._repository, this._unreadCubit)
    : super(HelpSupportChatInitState()) {
    listenForLogout();
  }

  final SupportChatRepository _repository;
  final SupportUnreadCubit _unreadCubit;

  static const int _pageSize = 30;
  static const Duration _pollInterval = Duration(minutes: 1);

  /// Newest first (same order returned by the API). The list view is
  /// reversed, so index 0 is rendered at the bottom.
  final List<SupportMessageModel> messages = [];

  bool isSending = false;
  bool isSendingImage = false;
  bool isLoadingOlder = false;
  bool _hasMoreOlder = true;
  bool get hasMoreOlder => _hasMoreOlder;

  bool _isFetchingMessages = false;
  bool _isPollingRequest = false;
  bool _isMarkingRead = false;
  bool _started = false;
  Timer? _pollTimer;

  /// Called when the support screen opens: resolves (or creates) the thread,
  /// loads the history and starts polling.
  Future<void> init() async {
    if (_started) {
      // Screen re-opened: refresh in the background, never blank the cache.
      _startPolling();
      await loadMessages(silent: true);
      return;
    }
    _started = true;
    final epoch = sessionEpoch;
    // Show the skeleton on the very first frame, before any async work, so
    // the screen never flashes the empty state.
    emit(SupportChatMessagesLoading());
    WidgetsBinding.instance.addObserver(this);

    // Warm the token used for authenticated image URLs
    // (`GET /api/support/messages/{id}/image`) alongside the conversation
    // round-trip.
    final tokenFuture = CacheTokenManger.getUserToken();

    // Opening the screen creates the support thread on first open. A failure
    // here must not block loading the history.
    final conversation = await _repository.getConversation();
    if (isClosed || sessionEndedSince(epoch)) return;
    conversation.fold(
      (failure) => logWarning(
        'HelpSupportChatCubit conversation failed: ${failure.errMessage}',
      ),
      (_) {},
    );

    await tokenFuture;
    if (isClosed || sessionEndedSince(epoch)) return;

    await loadMessages();
    if (isClosed || sessionEndedSince(epoch)) return;
    _startPolling();
  }

  /// The next user starts from an empty thread: polling stops and [init]
  /// runs from scratch the next time the screen opens.
  @override
  void onLoggedOut() {
    _stopPolling();
    WidgetsBinding.instance.removeObserver(this);
    messages.clear();
    isSending = false;
    isSendingImage = false;
    isLoadingOlder = false;
    _hasMoreOlder = true;
    _isFetchingMessages = false;
    _isPollingRequest = false;
    _isMarkingRead = false;
    _started = false;
    emit(HelpSupportChatInitState());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _startPolling();
        poll();
      case AppLifecycleState.paused ||
          AppLifecycleState.detached ||
          AppLifecycleState.inactive:
        _stopPolling();
      case AppLifecycleState.hidden:
        break;
    }
  }

  /// Loads the newest page of messages.
  ///
  /// [silent] is used by the polling loop: it must never show the full-screen
  /// loader or rebuild the list when nothing changed.
  Future<void> loadMessages({bool silent = false}) async {
    if (_isFetchingMessages) return;
    _isFetchingMessages = true;
    final showErrors = !silent && messages.isEmpty;
    if (showErrors) emit(SupportChatMessagesLoading());

    final epoch = sessionEpoch;
    final result = await _repository.getMessages(page: 1, perPage: _pageSize);
    if (isClosed || sessionEndedSince(epoch)) return;
    _isFetchingMessages = false;

    result.fold(
      (failure) {
        if (showErrors) {
          emit(SupportChatMessagesError(failure.errMessage));
        } else {
          logWarning('HelpSupportChatCubit load failed: ${failure.errMessage}');
        }
      },
      (data) {
        if (data.status != true) {
          if (showErrors) {
            emit(SupportChatMessagesError(_messageOrDefault(data.message)));
          }
          return;
        }
        final loaded = SupportChatRules.sortedMessagesDesc(
          data.messages ?? const [],
        );
        final changed = !SupportChatRules.sameMessageIds(messages, loaded);
        _replaceMessages(loaded);
        _updateHasMore(data.pagination?.total);

        if (!silent || changed || state is SupportChatMessagesError) {
          emit(SupportChatMessagesSuccess());
        }
        // Opening the chat marks staff replies as read; on silent polls only
        // do it when something new actually arrived.
        if (!silent || changed) markRead();
      },
    );
  }

  Future<void> loadOlderMessages() async {
    if (isLoadingOlder || !_hasMoreOlder || messages.isEmpty) return;
    final oldestId = messages.last.id;
    if (oldestId == null) return;

    isLoadingOlder = true;
    emit(SupportChatLoadingOlderMessages());

    final epoch = sessionEpoch;
    final result = await _repository.getMessages(
      beforeId: oldestId,
      page: 1,
      perPage: _pageSize,
    );
    if (isClosed || sessionEndedSince(epoch)) return;
    isLoadingOlder = false;

    result.fold(
      (failure) => emit(SupportChatOlderMessagesError(failure.errMessage)),
      (data) {
        if (data.status != true) {
          emit(SupportChatOlderMessagesError(_messageOrDefault(data.message)));
          return;
        }
        final older = SupportChatRules.filterNewMessages(
          data.messages ?? const [],
          messages,
        );
        if (older.isEmpty) {
          // Either no more history, or the backend reported more but
          // returned none: stop asking instead of re-fetching on every
          // scroll.
          _hasMoreOlder = false;
        } else {
          _replaceMessages(
            SupportChatRules.sortedMessagesDesc([...messages, ...older]),
          );
          _updateHasMore(data.pagination?.total);
        }
        emit(SupportChatMessagesSuccess());
      },
    );
  }

  /// Fetches messages newer than the newest one on screen.
  Future<void> poll() async {
    if (!_started || _isPollingRequest || isClosed) return;
    // Never race a message the user is currently sending.
    if (isSending || isSendingImage) return;

    final newestId = messages.isEmpty ? null : messages.first.id;
    if (newestId == null) {
      // Nothing loaded yet (or an empty thread): refresh silently.
      await loadMessages(silent: true);
      return;
    }

    _isPollingRequest = true;
    final epoch = sessionEpoch;
    final result = await _repository.getMessages(
      afterId: newestId,
      page: 1,
      perPage: _pageSize,
    );
    if (isClosed || sessionEndedSince(epoch)) return;
    _isPollingRequest = false;

    result.fold(
      (failure) =>
          logWarning('HelpSupportChatCubit poll failed: ${failure.errMessage}'),
      (data) {
        if (data.status != true) return;
        final incoming = SupportChatRules.filterNewMessages(
          SupportChatRules.sortedMessagesDesc(data.messages ?? const []),
          messages,
        );
        if (incoming.isEmpty) return;

        messages.insertAll(0, incoming);
        emit(SupportChatReceivingNewMessages());
        if (incoming.any((m) => m.fromSupport && m.isDeleted != true)) {
          markRead();
        }
      },
    );
  }

  Future<void> markRead() async {
    if (_isMarkingRead || isClosed) return;
    _isMarkingRead = true;
    try {
      final epoch = sessionEpoch;
      final result = await _repository.markRead();
      if (isClosed || sessionEndedSince(epoch)) return;
      result.fold(
        (failure) => logWarning(
          'HelpSupportChatCubit markRead failed: ${failure.errMessage}',
        ),
        (data) {
          _replaceMessages(SupportChatRules.markAllMessagesRead(messages));
          _unreadCubit.setCount(data.unreadCount ?? 0);
          emit(SupportChatMarkedRead());
        },
      );
    } finally {
      _isMarkingRead = false;
    }
  }

  Future<bool> sendText(String text) async {
    final body = text.trim();
    if (body.isEmpty || isSending) return false;
    isSending = true;
    emit(SupportChatMessageSending());

    final epoch = sessionEpoch;
    final result = await _repository.sendTextMessage(body: body);
    if (isClosed || sessionEndedSince(epoch)) return false;
    isSending = false;
    return _handleSent(result);
  }

  Future<bool> sendImage(String imagePath) async {
    if (isSendingImage) return false;

    if (!SupportChatRules.isAllowedImageExtension(imagePath)) {
      emit(SupportChatMessageSendError('unsupportedImageType'));
      return false;
    }
    if (!await SupportChatRules.validateImageFile(imagePath)) {
      emit(SupportChatMessageSendError('imageTooLarge'));
      return false;
    }

    isSendingImage = true;
    emit(SupportChatImageSending());

    final epoch = sessionEpoch;
    final result = await _repository.sendImageMessage(imagePath: imagePath);
    if (isClosed || sessionEndedSince(epoch)) return false;
    isSendingImage = false;
    return _handleSent(result);
  }

  /// Inserts the created message on success, emits an error otherwise.
  bool _handleSent(Either<Failure, SendSupportMessageResponse> result) {
    return result.fold(
      (failure) {
        emit(SupportChatMessageSendError(failure.errMessage));
        return false;
      },
      (data) {
        final message = data.supportMessage;
        if (data.status != true || message == null) {
          emit(SupportChatMessageSendError(_messageOrDefault(data.message)));
          return false;
        }
        if (message.id == null || messages.every((m) => m.id != message.id)) {
          messages.insert(0, message);
        }
        emit(SupportChatMessageSent());
        return true;
      },
    );
  }

  void _startPolling() {
    _stopPolling();
    _pollTimer = Timer.periodic(_pollInterval, (_) => poll());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _replaceMessages(List<SupportMessageModel> items) {
    messages
      ..clear()
      ..addAll(items);
  }

  void _updateHasMore(int? total) {
    _hasMoreOlder = SupportChatRules.hasMoreOlder(messages, total, _pageSize);
  }

  static String _messageOrDefault(String? message) =>
      (message == null || message.trim().isEmpty)
      ? LocaleKeys.errorUnexpected
      : message;

  @override
  Future<void> close() {
    _stopPolling();
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}
