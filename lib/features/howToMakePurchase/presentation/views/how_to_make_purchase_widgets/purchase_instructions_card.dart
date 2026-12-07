import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/howToMakePurchase/data/models/how_to_make_purchase_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

/// Server-rendered purchase instructions.
///
/// The API returns a full HTML article (hero, numbered sections, a note and a
/// checklist). Rendering it verbatim produces a wall of text with server-side
/// colours that do not match the app theme, so the article is split into
/// semantic blocks and each block is drawn as a themed card.
class PurchaseInstructionsCard extends StatelessWidget {
  const PurchaseInstructionsCard({super.key, required this.data});

  final Data data;

  @override
  Widget build(BuildContext context) {
    final blocks = _parseBlocks(data.html, data.title);

    if (blocks.isEmpty) {
      return _InstructionCard(
        block: _InstructionBlock(
          type: _BlockType.hero,
          title: data.title?.trim() ?? '',
          bodyHtml: _bodyHtmlFromRaw(data.html),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          _InstructionCard(block: blocks[i]),
          if (i != blocks.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

enum _BlockType { hero, step, note, checklist }

class _InstructionBlock {
  const _InstructionBlock({
    required this.type,
    required this.title,
    required this.bodyHtml,
    this.number,
  });

  final _BlockType type;
  final String title;
  final String bodyHtml;
  final int? number;
}

/// Parses the article into semantic blocks. Returns an empty list when the
/// markup does not follow the expected article/header/section structure, so
/// the caller can fall back to a single plain card.
List<_InstructionBlock> _parseBlocks(String? rawHtml, String? fallbackTitle) {
  if (rawHtml == null || rawHtml.trim().isEmpty) return const [];

  final article = html_parser.parse(rawHtml).querySelector('article');
  if (article == null) return const [];

  final hasSemanticBlocks = article.children.any(
    (element) =>
        const {'header', 'section', 'aside'}.contains(element.localName),
  );
  if (!hasSemanticBlocks) return const [];

  final blocks = <_InstructionBlock>[];
  var stepNumber = 0;

  for (final element in article.children) {
    switch (element.localName) {
      case 'header':
        blocks.add(
          _InstructionBlock(
            type: _BlockType.hero,
            title: _firstHeadingText(element) ?? (fallbackTitle?.trim() ?? ''),
            bodyHtml: _bodyHtml(element),
          ),
        );
      case 'aside':
        blocks.add(
          _InstructionBlock(
            type: _BlockType.note,
            title: _cleanTitle(_firstHeadingText(element)),
            bodyHtml: _bodyHtml(element),
          ),
        );
      case 'section':
        final title = _firstHeadingText(element);
        if (_hasBackground(element, const ['f0fdf4', 'dcfce7', '166534'])) {
          blocks.add(
            _InstructionBlock(
              type: _BlockType.checklist,
              title: _cleanTitle(title),
              bodyHtml: _bodyHtml(element),
            ),
          );
        } else if (_hasBackground(element, const [
          'fffbeb',
          'fef3c7',
          '92400e',
        ])) {
          blocks.add(
            _InstructionBlock(
              type: _BlockType.note,
              title: _cleanTitle(title),
              bodyHtml: _bodyHtml(element),
            ),
          );
        } else {
          stepNumber++;
          blocks.add(
            _InstructionBlock(
              type: _BlockType.step,
              title: _cleanTitle(title),
              bodyHtml: _bodyHtml(element),
              number: stepNumber,
            ),
          );
        }
      default:
        // Ignore non-content wrappers; the fallback card handles pages that do
        // not use the article/section structure at all.
        break;
    }
  }

  // Keep the page title visible even when the HTML has no hero header.
  final hasHero = blocks.any((block) => block.type == _BlockType.hero);
  if (!hasHero && (fallbackTitle?.trim().isNotEmpty ?? false)) {
    blocks.insert(
      0,
      _InstructionBlock(
        type: _BlockType.hero,
        title: fallbackTitle!.trim(),
        bodyHtml: '',
      ),
    );
  }

  return blocks;
}

String? _firstHeadingText(dom.Element element) {
  for (final tag in const ['h1', 'h2', 'h3', 'h4']) {
    final heading = element.querySelector(tag);
    final text = heading?.text.trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return null;
}

/// Serialises the element without its heading and without server inline
/// styles, so the app theme (including dark mode) controls the colours.
String _bodyHtml(dom.Element element) {
  final clone = element.clone(true);
  for (final tag in const ['h1', 'h2', 'h3', 'h4']) {
    clone.querySelector(tag)?.remove();
  }
  _stripInlineStyles(clone);
  return clone.innerHtml.trim();
}

String _bodyHtmlFromRaw(String? rawHtml) {
  if (rawHtml == null || rawHtml.trim().isEmpty) {
    return rawHtml?.trim() ?? '';
  }
  final article = html_parser.parse(rawHtml).querySelector('article');
  if (article == null) return rawHtml.trim();
  _stripInlineStyles(article);
  return article.innerHtml.trim();
}

void _stripInlineStyles(dom.Element element) {
  element.attributes.remove('style');
  for (final child in element.children) {
    _stripInlineStyles(child);
  }
}

bool _hasBackground(dom.Element element, List<String> colors) {
  final style = (element.attributes['style'] ?? '').toLowerCase().replaceAll(
    ' ',
    '',
  );
  return colors.any(style.contains);
}

/// Removes a leading list number such as "١. " or "1) " so the card badge can
/// show the step number without duplicating it in the title.
String _cleanTitle(String? title) {
  final trimmed = title?.trim() ?? '';
  if (trimmed.isEmpty) return trimmed;

  final withoutNumber = trimmed.replaceFirst(
    RegExp(r'^\s*[0-9٠-٩۰-۹]+\s*[\.\u066B\)\-–—:]\s*'),
    '',
  );
  return withoutNumber.isEmpty ? trimmed : withoutNumber;
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard({required this.block});

  final _InstructionBlock block;

  @override
  Widget build(BuildContext context) {
    return switch (block.type) {
      _BlockType.hero => _HeroCard(block: block),
      _BlockType.step => _StepCard(block: block),
      _BlockType.note => _NoteCard(block: block),
      _BlockType.checklist => _ChecklistCard(block: block),
    };
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.block});

  final _InstructionBlock block;

  @override
  Widget build(BuildContext context) {
    final tint = _surfaceTint(AppColors.mainColor, light: 0.08, dark: 0.16);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, AppColors.surface],
        ),
        border: Border.all(color: AppColors.mainColor.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.mainColor, AppColors.secondColor],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mainColor.withValues(alpha: 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  block.title,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
          if (block.bodyHtml.isNotEmpty) ...[
            const SizedBox(height: 12),
            _HtmlBody(html: block.bodyHtml),
          ],
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.block});

  final _InstructionBlock block;

  @override
  Widget build(BuildContext context) {
    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.mainColor, AppColors.secondColor],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mainColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${block.number ?? ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    block.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (block.bodyHtml.isNotEmpty) ...[
            const SizedBox(height: 12),
            _HtmlBody(html: block.bodyHtml),
          ],
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.block});

  final _InstructionBlock block;

  static const _amber = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: _surfaceTint(_amber, light: 0.1, dark: 0.16),
        border: Border.all(color: _amber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, size: 20, color: _amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  block.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                    color: AppColors.isDark
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
          if (block.bodyHtml.isNotEmpty) ...[
            const SizedBox(height: 10),
            _HtmlBody(html: block.bodyHtml),
          ],
        ],
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({required this.block});

  final _InstructionBlock block;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: _surfaceTint(AppColors.mainColor, light: 0.08, dark: 0.16),
        border: Border.all(color: AppColors.mainColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.checklist_rounded, size: 21, color: AppColors.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  block.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
          if (block.bodyHtml.isNotEmpty) ...[
            const SizedBox(height: 10),
            _HtmlBody(html: block.bodyHtml),
          ],
        ],
      ),
    );
  }
}

class _BaseCard extends StatelessWidget {
  const _BaseCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: AppColors.isDark ? 0.2 : 0.04,
            ),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _HtmlBody extends StatelessWidget {
  const _HtmlBody({required this.html});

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
        'h1': Style(
          fontSize: FontSize(18),
          fontWeight: FontWeight.bold,
          color: AppColors.accent,
          margin: Margins.only(bottom: 8),
        ),
        'h2': Style(
          fontSize: FontSize(16),
          fontWeight: FontWeight.bold,
          color: AppColors.accent,
          margin: Margins.only(bottom: 8),
        ),
        'h3': Style(
          fontSize: FontSize(15),
          fontWeight: FontWeight.bold,
          color: AppColors.text,
          margin: Margins.only(bottom: 6),
        ),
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
}

Color _surfaceTint(Color color, {required double light, required double dark}) {
  return Color.alphaBlend(
    color.withValues(alpha: AppColors.isDark ? dark : light),
    AppColors.surface,
  );
}
