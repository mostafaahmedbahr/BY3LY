import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/chatbot/data/models/chatbot_model.dart';
import 'package:by3ly/features/chatbot/data/repos/chatbot_repo.dart';
import 'package:by3ly/features/chatbot/presentation/view_model/chatbot_cubit.dart';
import 'package:by3ly/features/chatbot/presentation/view_model/chatbot_link_policy.dart';
import 'package:by3ly/features/chatbot/presentation/view_model/chatbot_states.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

const _signed =
    'https://by3li.axeviadigital.com/chatbot?user=12&lang=ar&expires=9&signature=abc';

class _FakeRepo implements ChatbotRepo {
  _FakeRepo(this.result);
  final Either<Failure, ChatbotModel> result;

  @override
  Future<Either<Failure, ChatbotModel>> getChatbot() async => result;
}

Future<ChatbotStates> _stateFor(Either<Failure, ChatbotModel> result) async {
  final cubit = ChatbotCubit(_FakeRepo(result));
  await cubit.fetch();
  await cubit.close();
  return cubit.state;
}

void main() {
  test('keeps the signed url whole and out of the logs', () async {
    final model = ChatbotModel.fromJson({
      'status': true,
      'data': {'url': _signed, 'path': '/chatbot'},
    });
    final state = await _stateFor(right(model));
    expect((state as ChatbotReady).url.toString(), _signed);
    expect(state.toString(), isNot(contains('signature')));
  });

  test('an untrusted or missing url is an error', () async {
    for (final url in ['https://evil.com/chatbot', null]) {
      final state = await _stateFor(
        right(ChatbotModel(status: true, url: url)),
      );
      expect(state, isA<ChatbotError>());
    }
  });

  test('a failure shows its message', () async {
    final state = await _stateFor(left(ServerFailure('403')));
    expect((state as ChatbotError).message, '403');
  });

  test('link policy', () {
    expect(chatbotLinkAction(_signed), ChatbotLinkAction.openInside);
    for (final url in [
      'https://wa.me/201141346668',
      'https://api.whatsapp.com/send?phone=201141346668',
      'whatsapp://send?phone=201141346668',
    ]) {
      expect(chatbotLinkAction(url), ChatbotLinkAction.openWhatsApp);
    }
    for (final url in [
      'https://evil.com',
      'http://wa.me/1',
      'javascript:alert(1)',
      'intent://x',
    ]) {
      expect(chatbotLinkAction(url), ChatbotLinkAction.block);
    }
  });
}
