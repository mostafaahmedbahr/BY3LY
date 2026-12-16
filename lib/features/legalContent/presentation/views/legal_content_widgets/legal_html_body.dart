import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/external_link_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

/// Renders a legal page's HTML with the app's typography and colours.
class LegalHtmlBody extends StatelessWidget {
  const LegalHtmlBody({super.key, required this.html});

  final String html;

  /// Links inside the page are server-controlled: only allowlisted HTTPS
  /// domains open, and only in the external browser.
  static Future<void> _openLink(String? url) async {
    final uri = ExternalLinkGuard.allow(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      logWarning('LegalHtmlBody: link tap failed — $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Html(
      data: html,
      onLinkTap: (url, _, _) => _openLink(url),
      style: {
        'body': Style(
          fontSize: FontSize(14),
          lineHeight: const LineHeight(1.8),
          color: context.colors.text,
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
        ),
        'h1': _heading(20, AppColors.mainColor),
        'h2': _heading(18, AppColors.mainColor),
        'h3': _heading(16, context.colors.text),
        'p': _paragraph,
        'li': _paragraph,
        'strong': Style(
          fontWeight: FontWeight.bold,
          color: context.colors.text,
        ),
        'a': Style(
          color: AppColors.mainColor,
          textDecoration: TextDecoration.underline,
        ),
        'hr': Style(color: context.colors.border),
      },
    );
  }

  static final Style _paragraph = Style(
    fontSize: FontSize(14),
    lineHeight: const LineHeight(1.8),
  );

  static Style _heading(double size, Color color) => Style(
    fontSize: FontSize(size),
    fontWeight: FontWeight.bold,
    color: color,
  );
}
