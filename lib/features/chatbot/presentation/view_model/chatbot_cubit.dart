import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/external_link_guard.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/chatbot_repo.dart';
import 'chatbot_states.dart';

/// Gets a fresh signed url for the assistant page.
class ChatbotCubit extends Cubit<ChatbotStates> {
  ChatbotCubit(this._repo) : super(const ChatbotLoading());

  final ChatbotRepo _repo;

  Future<void> fetch() async {
    emit(const ChatbotLoading());
    final result = await _repo.getChatbot();
    if (isClosed) return;
    result.fold((failure) => emit(ChatbotError(failure.errMessage)), (data) {
      // Only the app's own HTTPS host may be shown inside the app.
      final url = ExternalLinkGuard.allow(data.url);
      if (data.status != true || url == null) {
        logWarning('ChatbotCubit: missing or untrusted page url');
        emit(
          ChatbotError(
            data.status == true
                ? LocaleKeys.errorUnexpected.tr()
                : data.message ?? LocaleKeys.errorUnexpected.tr(),
          ),
        );
        return;
      }
      emit(ChatbotReady(url));
    });
  }

  /// The page itself failed to load (no internet, expired signature).
  void pageFailed() {
    if (!isClosed) emit(ChatbotError(LocaleKeys.chatbotLoadFailed.tr()));
  }
}
