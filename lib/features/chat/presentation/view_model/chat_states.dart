import '../../data/models/chat_models.dart';

abstract class ChatUnreadStates {}

class ChatUnreadInitState extends ChatUnreadStates {}

class ChatUnreadUpdated extends ChatUnreadStates {
  final int count;
  ChatUnreadUpdated(this.count);

  @override
  String toString() => 'ChatUnreadUpdated(count: $count)';
}

abstract class ConversationsStates {}

class ConversationsInitState extends ConversationsStates {}

class ConversationsLoading extends ConversationsStates {}

class ConversationsSuccess extends ConversationsStates {
  final ConversationsResponse response;
  ConversationsSuccess(this.response);
}

class ConversationsError extends ConversationsStates {
  final String message;
  ConversationsError(this.message);

  @override
  String toString() => 'ConversationsError(message: $message)';
}

class ConversationsPaginating extends ConversationsStates {}

class ConversationsPaginationError extends ConversationsStates {
  final String message;
  ConversationsPaginationError(this.message);
}

class ConversationsRefreshing extends ConversationsStates {}

class ConversationReadUpdated extends ConversationsStates {
  final int conversationId;
  ConversationReadUpdated(this.conversationId);
}

class ConversationDeleted extends ConversationsStates {
  final int conversationId;
  ConversationDeleted(this.conversationId);
}

class ConversationDeleteError extends ConversationsStates {
  final String message;
  ConversationDeleteError(this.message);
}

abstract class StartChatStates {}

class StartChatInitState extends StartChatStates {}

class StartChatLoading extends StartChatStates {}

class StartChatSuccess extends StartChatStates {
  final ConversationModel conversation;
  StartChatSuccess(this.conversation);
}

class StartChatError extends StartChatStates {
  final String message;
  StartChatError(this.message);
}

/// Everything the chat screen renders. Immutable: the cubit replaces it with
/// [copyWith] and emits it inside a [ChatStates], so the UI reads it from the
/// state instead of from fields on the cubit.
class ChatData {
  const ChatData._({
    required this.conversation,
    required this.messages,
    required this.isSending,
    required this.isSendingImage,
    required this.isLoadingOlder,
    required this.hasMoreOlder,
  });

  factory ChatData({
    required ConversationModel conversation,
    List<ChatMessageModel> messages = const [],
  }) => ChatData._(
    conversation: conversation,
    messages: List.unmodifiable(messages),
    isSending: false,
    isSendingImage: false,
    isLoadingOlder: false,
    hasMoreOlder: true,
  );

  final ConversationModel conversation;

  /// Newest first (same order returned by the API). The list view is reversed
  /// so index 0 is rendered at the bottom. Unmodifiable; a new list is made on
  /// every change, so comparing two lists by identity tells whether they changed.
  final List<ChatMessageModel> messages;

  final bool isSending;
  final bool isSendingImage;
  final bool isLoadingOlder;
  final bool hasMoreOlder;

  ChatData copyWith({
    ConversationModel? conversation,
    List<ChatMessageModel>? messages,
    bool? isSending,
    bool? isSendingImage,
    bool? isLoadingOlder,
    bool? hasMoreOlder,
  }) => ChatData._(
    conversation: conversation ?? this.conversation,
    messages: messages == null ? this.messages : List.unmodifiable(messages),
    isSending: isSending ?? this.isSending,
    isSendingImage: isSendingImage ?? this.isSendingImage,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
  );
}

/// The subclass says what just happened (the listener reacts to it); [data]
/// holds what is on screen.
abstract class ChatStates {
  const ChatStates(this.data);
  final ChatData data;
}

class ChatInitState extends ChatStates {
  const ChatInitState(super.data);
}

class ChatMessagesLoading extends ChatStates {
  const ChatMessagesLoading(super.data);
}

class ChatMessagesSuccess extends ChatStates {
  const ChatMessagesSuccess(super.data);
}

class ChatMessagesError extends ChatStates {
  const ChatMessagesError(super.data, this.message);
  final String message;
}

class ChatLoadingOlderMessages extends ChatStates {
  const ChatLoadingOlderMessages(super.data);
}

class ChatOlderMessagesError extends ChatStates {
  const ChatOlderMessagesError(super.data, this.message);
  final String message;
}

class ChatReceivingNewMessages extends ChatStates {
  const ChatReceivingNewMessages(super.data, this.incoming);
  final List<ChatMessageModel> incoming;
}

class ChatMessageSending extends ChatStates {
  const ChatMessageSending(super.data);
}

class ChatMessageSent extends ChatStates {
  const ChatMessageSent(super.data, this.message);
  final ChatMessageModel message;
}

class ChatMessageSendError extends ChatStates {
  const ChatMessageSendError(super.data, this.message);
  final String message;
}

class ChatImageSending extends ChatStates {
  const ChatImageSending(super.data);
}

class ChatMessageDeleting extends ChatStates {
  const ChatMessageDeleting(super.data, this.messageId);
  final int messageId;
}

class ChatMessageDeleted extends ChatStates {
  const ChatMessageDeleted(super.data, this.messageId);
  final int messageId;
}

class ChatMessageDeleteError extends ChatStates {
  const ChatMessageDeleteError(super.data, this.message);
  final String message;
}

class ChatConversationDeleting extends ChatStates {
  const ChatConversationDeleting(super.data);
}

class ChatConversationDeleted extends ChatStates {
  const ChatConversationDeleted(super.data);
}

class ChatConversationDeleteError extends ChatStates {
  const ChatConversationDeleteError(super.data, this.message);
  final String message;
}

class ChatMarkedRead extends ChatStates {
  const ChatMarkedRead(super.data, this.unreadCount);
  final int unreadCount;
}
