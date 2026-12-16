import 'package:by3ly/features/chat/data/models/chat_models.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_states.dart';
import 'package:by3ly/features/chat/presentation/views/chat_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final d = ChatData(conversation: ConversationModel(id: 1));

  group('ChatView.shouldRebuild', () {
    test('message traffic does not rebuild the whole scaffold', () {
      final previous = ChatInitState(d);
      expect(ChatView.shouldRebuild(previous, ChatMessagesLoading(d)), isFalse);
      expect(ChatView.shouldRebuild(previous, ChatMessagesSuccess(d)), isFalse);
      expect(
        ChatView.shouldRebuild(previous, ChatReceivingNewMessages(d, const [])),
        isFalse,
      );
      expect(ChatView.shouldRebuild(previous, ChatMarkedRead(d, 3)), isFalse);
    });

    test('scaffold-affecting states still rebuild it', () {
      final previous = ChatInitState(d);
      expect(
        ChatView.shouldRebuild(previous, ChatConversationDeleting(d)),
        isTrue,
      );
      expect(
        ChatView.shouldRebuild(previous, ChatConversationDeleted(d)),
        isTrue,
      );
      expect(ChatView.shouldRebuild(previous, ChatMessageSending(d)), isTrue);
      expect(ChatView.shouldRebuild(previous, ChatImageSending(d)), isTrue);
      expect(
        ChatView.shouldRebuild(previous, ChatMessageSendError(d, 'x')),
        isTrue,
      );
    });

    test('leaving the deleting state hides the progress bar', () {
      expect(
        ChatView.shouldRebuild(
          ChatConversationDeleting(d),
          ChatReceivingNewMessages(d, const []),
        ),
        isTrue,
      );
    });
  });
}
