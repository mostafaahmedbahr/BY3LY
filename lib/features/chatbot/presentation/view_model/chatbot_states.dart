sealed class ChatbotStates {
  const ChatbotStates();
}

final class ChatbotLoading extends ChatbotStates {
  const ChatbotLoading();

  @override
  String toString() => 'ChatbotLoading';
}

/// The signed [url] is ready. Kept out of [toString]: it must not be logged.
final class ChatbotReady extends ChatbotStates {
  const ChatbotReady(this.url);
  final Uri url;

  @override
  String toString() => 'ChatbotReady';
}

final class ChatbotError extends ChatbotStates {
  const ChatbotError(this.message);
  final String message;

  @override
  String toString() => 'ChatbotError(message: $message)';
}
