import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/chat/data/models/chat_models.dart';
import 'package:by3ly/features/chat/data/repos/chat_repository.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_cubit.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_states.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:by3ly/features/chat/presentation/view_model/conversations_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeChatRepository implements ChatRepository {
  Either<Failure, SendMessageResponse>? sendResult;
  Either<Failure, DeletedMessageResponse>? deleteMessageResult;
  Either<Failure, ChatUnreadResponse>? deleteConversationResult;
  Either<Failure, ConversationsResponse>? conversationsResult;

  @override
  Future<Either<Failure, SendMessageResponse>> sendTextMessage({
    required int conversationId,
    required String body,
  }) async => sendResult!;

  @override
  Future<Either<Failure, SendMessageResponse>> sendImageMessage({
    required int conversationId,
    required String imagePath,
  }) async => sendResult!;

  @override
  Future<Either<Failure, DeletedMessageResponse>> deleteMessage({
    required int conversationId,
    required int messageId,
  }) async => deleteMessageResult!;

  @override
  Future<Either<Failure, ChatUnreadResponse>> deleteConversation({
    required int conversationId,
  }) async => deleteConversationResult!;

  @override
  Future<Either<Failure, ConversationsResponse>> getConversations({
    int page = 1,
    int perPage = 15,
  }) async => conversationsResult!;

  @override
  Future<Either<Failure, ChatUnreadResponse>> markConversationRead({
    required int conversationId,
  }) async => right(ChatUnreadResponse(status: true, unreadCount: 0));

  @override
  Future<Either<Failure, ChatUnreadResponse>> getUnreadCount() async =>
      right(ChatUnreadResponse(status: true, unreadCount: 0));

  @override
  Future<Either<Failure, ChatMessagesResponse>> getMessages({
    required int conversationId,
    int? beforeId,
    int? afterId,
    int page = 1,
    int perPage = 30,
  }) async => right(ChatMessagesResponse(status: true));

  @override
  Future<Either<Failure, CreateConversationResponse>> createConversation({
    int? productId,
    int? userId,
    String? body,
  }) async => right(CreateConversationResponse(status: false));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeChatRepository repo;
  late ChatUnreadCubit unread;

  setUp(() {
    repo = _FakeChatRepository();
    unread = ChatUnreadCubit(repo);
  });

  tearDown(() => unread.close());

  ChatCubit buildChat() =>
      ChatCubit(repo, unread, conversation: ConversationModel(id: 1));

  group('ChatCubit.sendText', () {
    test('adds the sent message and updates the conversation', () async {
      final cubit = buildChat();
      final sent = ChatMessageModel(id: 10, body: 'hi', isMine: true);
      repo.sendResult = right(
        SendMessageResponse(status: true, chatMessage: sent),
      );

      expect(await cubit.sendText('  hi  '), isTrue);
      expect(cubit.state.data.messages.single.id, 10);
      expect(cubit.state.data.conversation.lastMessage?.id, 10);
      expect(cubit.state, isA<ChatMessageSent>());
      expect(cubit.state.data.isSending, isFalse);
      await cubit.close();
    });

    test('blank text is ignored', () async {
      final cubit = buildChat();
      expect(await cubit.sendText('   '), isFalse);
      expect(cubit.state, isA<ChatInitState>());
      await cubit.close();
    });

    test('a status=false response is reported as an error', () async {
      final cubit = buildChat();
      repo.sendResult = right(
        SendMessageResponse(status: false, message: 'blocked'),
      );

      expect(await cubit.sendText('hi'), isFalse);
      final state = cubit.state as ChatMessageSendError;
      expect(state.message, 'blocked');
      expect(cubit.state.data.messages, isEmpty);
      await cubit.close();
    });

    test('a failure is reported as an error', () async {
      final cubit = buildChat();
      repo.sendResult = left(ServerFailure('offline'));

      expect(await cubit.sendText('hi'), isFalse);
      expect((cubit.state as ChatMessageSendError).message, 'offline');
      await cubit.close();
    });
  });

  group('ChatCubit.deleteMessage', () {
    test('without a returned message the local copy is wiped', () async {
      final cubit = buildChat();
      final original = ChatMessageModel(
        id: 5,
        isMine: true,
        type: 'text',
        body: 'secret',
      );
      cubit.seedMessages(
        [original],
        conversation: cubit.state.data.conversation.copyWith(
          lastMessage: original,
        ),
      );
      repo.deleteMessageResult = right(DeletedMessageResponse(status: true));

      await cubit.deleteMessage(original);

      final local = cubit.state.data.messages.single;
      expect(local.isDeleted, isTrue);
      expect(local.body, isNull);
      expect(cubit.state.data.conversation.lastMessage?.isDeleted, isTrue);
      expect(cubit.state, isA<ChatMessageDeleted>());
      await cubit.close();
    });

    test('a failure keeps the message', () async {
      final cubit = buildChat();
      final original = ChatMessageModel(id: 5, isMine: true, body: 'x');
      cubit.seedMessages([original]);
      repo.deleteMessageResult = left(ServerFailure('nope'));

      await cubit.deleteMessage(original);

      expect(cubit.state.data.messages.single.body, 'x');
      expect(cubit.state, isA<ChatMessageDeleteError>());
      await cubit.close();
    });
  });

  group('ConversationsCubit.deleteConversation', () {
    ConversationsResponse page(List<ConversationModel> items) =>
        ConversationsResponse(
          status: true,
          data: ConversationsData(conversations: items),
        );

    test('a failure restores the conversation and the badge', () async {
      final cubit = ConversationsCubit(repo, unread);
      repo.conversationsResult = right(
        page([
          ConversationModel(id: 1, unreadCount: 2),
          ConversationModel(id: 2, unreadCount: 0),
        ]),
      );
      await cubit.getConversations();
      expect(unread.count, 2);

      repo.deleteConversationResult = left(ServerFailure('nope'));
      await cubit.deleteConversation(1);

      expect(cubit.conversations.map((c) => c.id), [1, 2]);
      expect(unread.count, 2);
      expect(cubit.state, isA<ConversationDeleteError>());
      await cubit.close();
    });

    test('success keeps it removed and syncs the server count', () async {
      final cubit = ConversationsCubit(repo, unread);
      repo.conversationsResult = right(
        page([ConversationModel(id: 1, unreadCount: 2)]),
      );
      await cubit.getConversations();

      repo.deleteConversationResult = right(
        ChatUnreadResponse(status: true, unreadCount: 0),
      );
      await cubit.deleteConversation(1);

      expect(cubit.conversations, isEmpty);
      expect(unread.count, 0);
      await cubit.close();
    });
  });
}
