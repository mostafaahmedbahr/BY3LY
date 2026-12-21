import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../view_model/chatbot_cubit.dart';
import '../../view_model/chatbot_link_policy.dart';

/// Shows the signed assistant page; links leave it only as
/// [chatbotLinkAction] allows.
class ChatbotWebView extends StatefulWidget {
  const ChatbotWebView({super.key, required this.url});

  final Uri url;

  @override
  State<ChatbotWebView> createState() => _ChatbotWebViewState();
}

class _ChatbotWebViewState extends State<ChatbotWebView> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ChatbotCubit>();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? false) cubit.pageFailed();
          },
          onHttpError: (error) {
            // Also called for images and scripts: only the page matters.
            if (error.request?.uri.path == widget.url.path) cubit.pageFailed();
          },
          onNavigationRequest: _onNavigation,
        ),
      )
      ..loadRequest(widget.url);
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    switch (chatbotLinkAction(request.url)) {
      case ChatbotLinkAction.openInside:
        return NavigationDecision.navigate;
      case ChatbotLinkAction.openWhatsApp:
        _openWhatsApp(Uri.parse(request.url));
      case ChatbotLinkAction.block:
        logWarning('ChatbotWebView: blocked a link outside the allowlist');
    }
    return NavigationDecision.prevent;
  }

  Future<void> _openWhatsApp(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      logWarning('ChatbotWebView: WhatsApp failed to open: $e');
    }
    if (opened || !mounted) return;
    Toast.showErrorToast(
      context: context,
      msg: context.tr(LocaleKeys.theLinkCannotBeOpened),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_loading) const CustomLoading(),
      ],
    );
  }
}
