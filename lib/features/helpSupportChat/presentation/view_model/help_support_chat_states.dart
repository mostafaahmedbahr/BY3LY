// States are not `const` on purpose: a const instance is identical to the
// previous one, and Cubit.emit drops a state equal to the current state.
sealed class HelpSupportChatStates {}

final class HelpSupportChatInitState extends HelpSupportChatStates {}

final class SupportChatMessagesLoading extends HelpSupportChatStates {}

final class SupportChatMessagesSuccess extends HelpSupportChatStates {}

final class SupportChatMessagesError extends HelpSupportChatStates {
  SupportChatMessagesError(this.message);
  final String message;
}

final class SupportChatLoadingOlderMessages extends HelpSupportChatStates {}

final class SupportChatOlderMessagesError extends HelpSupportChatStates {
  SupportChatOlderMessagesError(this.message);
  final String message;
}

final class SupportChatReceivingNewMessages extends HelpSupportChatStates {}

final class SupportChatMessageSending extends HelpSupportChatStates {}

final class SupportChatImageSending extends HelpSupportChatStates {}

final class SupportChatMessageSent extends HelpSupportChatStates {}

final class SupportChatMessageSendError extends HelpSupportChatStates {
  SupportChatMessageSendError(this.message);
  final String message;
}

final class SupportChatMarkedRead extends HelpSupportChatStates {}
