import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

/// What an instruction block is drawn as.
enum InstructionBlockType { hero, step, note, checklist }

/// One themed card of the purchase instructions.
class InstructionBlock {
  const InstructionBlock({
    required this.type,
    required this.title,
    required this.bodyHtml,
    this.number,
  });

  final InstructionBlockType type;
  final String title;

  /// Block body without its heading and without server inline styles.
  final String bodyHtml;

  /// 1-based position, for [InstructionBlockType.step] only.
  final int? number;
}

/// Splits the server's HTML article into themed blocks.
///
/// The API returns a full article (hero header, numbered sections, a note and
/// a checklist) styled with server-side colours that do not match the app
/// theme. Each semantic element becomes one [InstructionBlock]; when the
/// markup does not follow that structure, the whole page becomes a single
/// hero block so nothing is ever lost.
abstract final class InstructionBlocksParser {
  static const _headings = ['h1', 'h2', 'h3', 'h4'];
  static const _checklistColors = ['f0fdf4', 'dcfce7', '166534'];
  static const _noteColors = ['fffbeb', 'fef3c7', '92400e'];

  /// Matches a leading list number such as "١. " or "1) ".
  static final _leadingNumber = RegExp(r'^\s*[0-9٠-٩۰-۹]+\s*[\.٫\)\-–—:]\s*');

  static List<InstructionBlock> parse(String? rawHtml, String? pageTitle) {
    final title = pageTitle?.trim() ?? '';
    final blocks = _semanticBlocks(rawHtml, title);
    if (blocks.isNotEmpty) return blocks;
    return [
      InstructionBlock(
        type: InstructionBlockType.hero,
        title: title,
        bodyHtml: _wholeBodyHtml(rawHtml),
      ),
    ];
  }

  /// Returns an empty list when the markup is not an article made of
  /// header/section/aside elements.
  static List<InstructionBlock> _semanticBlocks(String? rawHtml, String title) {
    final article = _article(rawHtml);
    if (article == null) return const [];

    final hasSemanticBlocks = article.children.any(
      (e) => const {'header', 'section', 'aside'}.contains(e.localName),
    );
    if (!hasSemanticBlocks) return const [];

    final blocks = <InstructionBlock>[];
    var stepNumber = 0;

    for (final element in article.children) {
      final block = switch (element.localName) {
        'header' => InstructionBlock(
          type: InstructionBlockType.hero,
          title: _firstHeadingText(element) ?? title,
          bodyHtml: _bodyHtml(element),
        ),
        'aside' => _titled(InstructionBlockType.note, element),
        'section' when _hasBackground(element, _checklistColors) => _titled(
          InstructionBlockType.checklist,
          element,
        ),
        'section' when _hasBackground(element, _noteColors) => _titled(
          InstructionBlockType.note,
          element,
        ),
        'section' => _titled(
          InstructionBlockType.step,
          element,
          number: ++stepNumber,
        ),
        // Non-content wrappers are ignored.
        _ => null,
      };
      if (block != null) blocks.add(block);
    }

    // Keep the page title visible even when the HTML has no hero header.
    final hasHero = blocks.any((b) => b.type == InstructionBlockType.hero);
    if (!hasHero && title.isNotEmpty) {
      blocks.insert(
        0,
        InstructionBlock(
          type: InstructionBlockType.hero,
          title: title,
          bodyHtml: '',
        ),
      );
    }
    return blocks;
  }

  static InstructionBlock _titled(
    InstructionBlockType type,
    dom.Element element, {
    int? number,
  }) => InstructionBlock(
    type: type,
    title: _cleanTitle(_firstHeadingText(element)),
    bodyHtml: _bodyHtml(element),
    number: number,
  );

  static dom.Element? _article(String? rawHtml) {
    if (rawHtml == null || rawHtml.trim().isEmpty) return null;
    return html_parser.parse(rawHtml).querySelector('article');
  }

  static String? _firstHeadingText(dom.Element element) {
    for (final tag in _headings) {
      final text = element.querySelector(tag)?.text.trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return null;
  }

  /// Serialises [element] without its heading and without server inline
  /// styles, so the app theme (including dark mode) controls the colours.
  static String _bodyHtml(dom.Element element) {
    final clone = element.clone(true);
    for (final tag in _headings) {
      clone.querySelector(tag)?.remove();
    }
    _stripInlineStyles(clone);
    return clone.innerHtml.trim();
  }

  /// Body for the fallback card: the article without styles when there is
  /// one, otherwise the raw HTML.
  static String _wholeBodyHtml(String? rawHtml) {
    final article = _article(rawHtml);
    if (article == null) return rawHtml?.trim() ?? '';
    _stripInlineStyles(article);
    return article.innerHtml.trim();
  }

  static void _stripInlineStyles(dom.Element element) {
    element.attributes.remove('style');
    for (final child in element.children) {
      _stripInlineStyles(child);
    }
  }

  static bool _hasBackground(dom.Element element, List<String> colors) {
    final style = (element.attributes['style'] ?? '').toLowerCase().replaceAll(
      ' ',
      '',
    );
    return colors.any(style.contains);
  }

  /// Drops a leading list number so the card badge can show the step number
  /// without duplicating it in the title.
  static String _cleanTitle(String? title) {
    final trimmed = title?.trim() ?? '';
    if (trimmed.isEmpty) return trimmed;
    final withoutNumber = trimmed.replaceFirst(_leadingNumber, '');
    return withoutNumber.isEmpty ? trimmed : withoutNumber;
  }
}
