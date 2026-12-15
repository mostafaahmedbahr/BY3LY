import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/features/chat/data/models/chat_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('envelope parsing tolerates an empty `data`', () {
    // Laravel encodes an empty object as `[]`.
    test('ChatUnreadResponse', () {
      final r = ChatUnreadResponse.fromJson({'status': true, 'data': []});
      expect(r.status, isTrue);
      expect(r.unreadCount, isNull);
    });

    test('SendMessageResponse / DeletedMessageResponse', () {
      expect(
        SendMessageResponse.fromJson({'status': true, 'data': []}).chatMessage,
        isNull,
      );
      final deleted = DeletedMessageResponse.fromJson({
        'status': true,
        'data': [],
      });
      expect(deleted.status, isTrue);
      expect(deleted.chatMessage, isNull);
    });

    test('CreateConversationResponse', () {
      final r = CreateConversationResponse.fromJson({
        'status': false,
        'data': [],
      });
      expect(r.conversation, isNull);
    });

    test('ConversationsResponse / ChatMessagesResponse', () {
      expect(
        ConversationsResponse.fromJson({'status': true, 'data': []}).data,
        isNull,
      );
      expect(
        ChatMessagesResponse.fromJson({'status': true, 'data': []}).data,
        isNull,
      );
    });
  });

  test('nested objects and lists are parsed', () {
    final r = ConversationsResponse.fromJson({
      'status': true,
      'data': {
        'conversations': [
          {
            'id': '7',
            'other_user': {'id': 2, 'name': 'Ali'},
            'product': {'id': 3, 'price': '4500000'},
            'last_message': {'id': 9, 'type': 'text', 'body': 'hi'},
            'unread_count': '2',
          },
          'not-a-map',
        ],
        'pagination': {'current_page': 1, 'last_page': 3},
        'unread_count': 5,
      },
    });
    final conversation = r.data!.conversations!.single;
    expect(conversation.id, 7);
    expect(conversation.otherUser?.name, 'Ali');
    expect(conversation.product?.priceLabel, '4,500,000');
    expect(conversation.lastMessage?.body, 'hi');
    expect(conversation.unreadCount, 2);
    expect(r.data!.pagination?.lastPage, 3);
    expect(r.data!.unreadCount, 5);
  });

  group('ChatMessageModel.imageUrl', () {
    test('absolute URL is kept', () {
      final m = ChatMessageModel(image: 'https://cdn.test/a.png');
      expect(m.imageUrl, 'https://cdn.test/a.png');
    });
    test('relative path is resolved against the API base', () {
      final m = ChatMessageModel(image: '/storage/a.png');
      expect(m.imageUrl, '${EndPoints.baseUrl}storage/a.png');
    });
    test('missing image gives an empty string', () {
      expect(ChatMessageModel().imageUrl, '');
    });
  });

  test('asDeleted clears the content but keeps identity', () {
    final m = ChatMessageModel(
      id: 4,
      isMine: true,
      type: 'image',
      body: 'secret',
      image: 'a.png',
      createdAt: '2026-01-01T10:00:00Z',
    );
    final deleted = m.asDeleted();
    expect(deleted.id, 4);
    expect(deleted.isMine, isTrue);
    expect(deleted.createdAt, m.createdAt);
    expect(deleted.isDeleted, isTrue);
    expect(deleted.body, isNull);
    expect(deleted.image, isNull);
    expect(deleted.isImage, isFalse);
  });
}
