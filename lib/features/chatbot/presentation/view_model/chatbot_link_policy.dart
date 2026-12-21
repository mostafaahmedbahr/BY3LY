import 'package:by3ly/core/utils/external_link_guard.dart';

enum ChatbotLinkAction { openInside, openWhatsApp, block }

/// What to do with a link the assistant page navigates to: the app's own
/// host stays inside, WhatsApp support opens its app, the rest is blocked.
ChatbotLinkAction chatbotLinkAction(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return ChatbotLinkAction.block;
  if (url == 'about:blank' || ExternalLinkGuard.allow(url) != null) {
    return ChatbotLinkAction.openInside;
  }
  final isWhatsApp =
      uri.scheme == 'whatsapp' ||
      (uri.scheme == 'https' &&
          const {'wa.me', 'api.whatsapp.com'}.contains(uri.host));
  return isWhatsApp ? ChatbotLinkAction.openWhatsApp : ChatbotLinkAction.block;
}
