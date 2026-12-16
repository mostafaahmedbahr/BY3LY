import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/app_language.dart';

/// One language in the picker: flag, native name, optional translated name
/// and a selection badge that turns into a spinner while switching to it.
class LanguageOptionCard extends StatelessWidget {
  const LanguageOptionCard({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.loading = false,
  });

  final AppLanguage language;
  final String? subtitle;
  final bool selected;
  final bool loading;

  /// Null disables the card (while a switch is running).
  final VoidCallback? onTap;

  static const double _radius = 20;
  static const Duration _duration = Duration(milliseconds: 240);

  @override
  Widget build(BuildContext context) {
    final accent = language.accent;
    final highlighted = selected || loading;
    final status = context.tr(
      selected ? LocaleKeys.selected : LocaleKeys.available,
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: '${language.nativeName}, $status',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          splashColor: accent.withValues(alpha: 0.12),
          highlightColor: accent.withValues(alpha: 0.06),
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              color: highlighted
                  ? accent.withValues(alpha: 0.08)
                  : context.colors.surface,
              border: Border.all(
                color: highlighted
                    ? accent
                    : context.colors.border.withValues(alpha: 0.6),
                width: highlighted ? 1.6 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: highlighted
                      ? accent.withValues(alpha: 0.22)
                      : Colors.black.withValues(alpha: 0.05),
                  blurRadius: highlighted ? 18 : 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                _Flag(asset: language.flag),
                const SizedBox(width: 12),
                Expanded(
                  child: _Texts(title: language.nativeName, subtitle: subtitle),
                ),
                const SizedBox(width: 8),
                _SelectionBadge(selected: selected, loading: loading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag({required this.asset});

  final String asset;

  static const double _size = 70;
  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _size,
      width: _size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          // Decode at display size instead of the full asset resolution.
          cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).round(),
        ),
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts({required this.title, required this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            height: 1.15,
            color: context.colors.text,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Empty ring when available, a gold check when selected, a spinner while
/// switching to this language.
class _SelectionBadge extends StatelessWidget {
  const _SelectionBadge({required this.selected, required this.loading});

  final bool selected;
  final bool loading;

  static const double _size = 36;
  static const Duration _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final filled = selected && !loading;
    return AnimatedContainer(
      duration: _duration,
      height: _size,
      width: _size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.yellowColor : context.colors.surfaceVariant,
        boxShadow: filled
            ? [
                BoxShadow(
                  color: AppColors.yellowColor.withValues(alpha: 0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: AnimatedSwitcher(
        duration: _duration,
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: child,
        ),
        child: loading
            ? Padding(
                key: const ValueKey('loading'),
                padding: const EdgeInsets.all(9),
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: context.colors.accent,
                ),
              )
            : Icon(
                selected ? Icons.check_rounded : Icons.circle_outlined,
                key: ValueKey(selected),
                color: selected ? Colors.white : context.colors.textSecondary,
                size: 20,
              ),
      ),
    );
  }
}
