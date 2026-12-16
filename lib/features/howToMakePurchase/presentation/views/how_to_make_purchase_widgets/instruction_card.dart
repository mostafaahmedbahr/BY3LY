import 'package:by3ly/core/utils/app_theme/app_theme_extension.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import '../../view_model/instruction_blocks_parser.dart';
import 'instruction_html_body.dart';

/// One themed card of the purchase instructions; its look follows the
/// block's [InstructionBlockType].
class InstructionCard extends StatelessWidget {
  const InstructionCard({super.key, required this.block});

  final InstructionBlock block;

  static const _amber = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    return switch (block.type) {
      InstructionBlockType.hero => _CardFrame(
        block: block,
        padding: 18,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _tint(context, AppColors.mainColor),
              context.colors.surface,
            ],
          ),
          border: Border.all(
            color: AppColors.mainColor.withValues(alpha: 0.22),
          ),
        ),
        leading: const _GradientBadge(
          size: 40,
          radius: 12,
          shadowAlpha: 0.32,
          blur: 10,
          offsetY: 4,
          child: Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: 21,
          ),
        ),
        leadingGap: 12,
        titleStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          height: 1.35,
          color: context.colors.accent,
        ),
        bodyGap: 12,
      ),
      InstructionBlockType.step => _CardFrame(
        block: block,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.colors.border.withValues(alpha: 0.7),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.isDarkMode ? 0.2 : 0.04,
              ),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        leading: _GradientBadge(
          size: 30,
          radius: 10,
          shadowAlpha: 0.3,
          blur: 8,
          offsetY: 3,
          child: Text(
            '${block.number ?? ''}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        leadingGap: 10,
        alignTitleToTop: true,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          height: 1.4,
          color: context.colors.text,
        ),
        bodyGap: 12,
      ),
      InstructionBlockType.note => _CardFrame(
        block: block,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: _tint(context, _amber, light: 0.1),
          border: Border.all(color: _amber.withValues(alpha: 0.35)),
        ),
        leading: const Icon(
          Icons.info_outline_rounded,
          size: 20,
          color: _amber,
        ),
        titleStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          height: 1.4,
          color: context.isDarkMode
              ? const Color(0xFFFBBF24)
              : const Color(0xFF92400E),
        ),
      ),
      InstructionBlockType.checklist => _CardFrame(
        block: block,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: _tint(context, AppColors.mainColor),
          border: Border.all(color: AppColors.mainColor.withValues(alpha: 0.3)),
        ),
        leading: Icon(
          Icons.checklist_rounded,
          size: 21,
          color: context.colors.accent,
        ),
        titleStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          height: 1.4,
          color: context.colors.accent,
        ),
      ),
    };
  }

  /// [color] blended onto the surface, stronger in dark mode.
  static Color _tint(
    BuildContext context,
    Color color, {
    double light = 0.08,
    double dark = 0.16,
  }) {
    return Color.alphaBlend(
      color.withValues(alpha: context.isDarkMode ? dark : light),
      context.colors.surface,
    );
  }
}

/// Shared layout of every card: a leading badge or icon beside the title,
/// then the HTML body.
class _CardFrame extends StatelessWidget {
  const _CardFrame({
    required this.block,
    required this.decoration,
    required this.leading,
    required this.titleStyle,
    this.padding = 16,
    this.leadingGap = 8,
    this.bodyGap = 10,
    this.alignTitleToTop = false,
  });

  final InstructionBlock block;
  final BoxDecoration decoration;
  final Widget leading;
  final TextStyle titleStyle;
  final double padding;
  final double leadingGap;
  final double bodyGap;

  /// Top-aligns the title with a small nudge so it lines up with a badge
  /// taller than one line of text.
  final bool alignTitleToTop;

  @override
  Widget build(BuildContext context) {
    final title = Text(block.title, style: titleStyle);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: alignTitleToTop
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              leading,
              SizedBox(width: leadingGap),
              Expanded(
                child: alignTitleToTop
                    ? Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: title,
                      )
                    : title,
              ),
            ],
          ),
          if (block.bodyHtml.isNotEmpty) ...[
            SizedBox(height: bodyGap),
            InstructionHtmlBody(html: block.bodyHtml),
          ],
        ],
      ),
    );
  }
}

/// Rounded square with the brand gradient and a soft glow.
class _GradientBadge extends StatelessWidget {
  const _GradientBadge({
    required this.size,
    required this.radius,
    required this.shadowAlpha,
    required this.blur,
    required this.offsetY,
    required this.child,
  });

  final double size;
  final double radius;
  final double shadowAlpha;
  final double blur;
  final double offsetY;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.mainColor, AppColors.secondColor],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainColor.withValues(alpha: shadowAlpha),
            blurRadius: blur,
            offset: Offset(0, offsetY),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}
