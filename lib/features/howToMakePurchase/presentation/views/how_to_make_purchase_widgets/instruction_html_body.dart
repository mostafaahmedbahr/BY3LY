import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

/// Renders a block body with the app's typography and colours.
class InstructionHtmlBody extends StatelessWidget {
  const InstructionHtmlBody({super.key, required this.html});

  final String html;

  @override
  Widget build(BuildContext context) {
    if (html.trim().isEmpty) return const SizedBox.shrink();

    return Html(
      data: html,
      style: {
        'body': Style(
          fontSize: FontSize(14),
          lineHeight: const LineHeight(1.7),
          color: AppColors.text,
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
        ),
        'p': Style(
          margin: Margins.only(bottom: 10),
          padding: HtmlPaddings.zero,
        ),
        'h1': _heading(18, AppColors.accent, 8),
        'h2': _heading(16, AppColors.accent, 8),
        'h3': _heading(15, AppColors.text, 6),
        'ul': Style(
          margin: Margins.only(bottom: 4),
          padding: HtmlPaddings.only(inlineStart: 20),
        ),
        'ol': Style(
          margin: Margins.only(bottom: 4),
          padding: HtmlPaddings.only(inlineStart: 22),
        ),
        'li': Style(
          fontSize: FontSize(14),
          lineHeight: const LineHeight(1.7),
          margin: Margins.only(bottom: 5),
        ),
        'strong': Style(fontWeight: FontWeight.bold, color: AppColors.text),
        'b': Style(fontWeight: FontWeight.bold, color: AppColors.text),
        'a': Style(
          color: AppColors.accent,
          textDecoration: TextDecoration.underline,
        ),
        'hr': Style(
          color: AppColors.border,
          margin: Margins.symmetric(vertical: 10),
        ),
      },
    );
  }

  static Style _heading(double size, Color color, double bottom) => Style(
    fontSize: FontSize(size),
    fontWeight: FontWeight.bold,
    color: color,
    margin: Margins.only(bottom: bottom),
  );
}
