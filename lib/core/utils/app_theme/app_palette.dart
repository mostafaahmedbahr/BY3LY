import 'package:flutter/material.dart';

import '../app_colors/app_colors.dart';

/// Theme-aware colors of the app, carried by the active [ThemeData].
///
/// Read them with `context.colors` (see [AppPaletteContext]). Because they
/// come from [Theme.of], every widget that reads one rebuilds by itself when
/// the theme changes, and [lerp] lets the switch animate.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.text,
    required this.textSecondary,
    required this.border,
    required this.accent,
    required this.shadow,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  /// Page / scaffold background.
  final Color background;

  /// Cards, inputs, dialogs and other elevated surfaces.
  final Color surface;

  /// Slightly tinted surface used for chips and secondary cards.
  final Color surfaceVariant;

  /// Primary text / icon color.
  final Color text;

  /// Secondary text (hints, captions).
  final Color textSecondary;

  /// Borders and dividers.
  final Color border;

  /// Brand color tuned for contrast on the current background.
  final Color accent;

  /// Shadow color that stays visible on both themes.
  final Color shadow;

  /// Skeleton-loader colors.
  final Color shimmerBase;
  final Color shimmerHighlight;

  static const AppPalette light = AppPalette(
    background: AppColors.whiteColor,
    surface: AppColors.whiteColor,
    surfaceVariant: AppColors.grey2Color,
    text: AppColors.blackColor,
    textSecondary: AppColors.greyColor,
    border: AppColors.lightBorderColor,
    accent: AppColors.mainColor,
    shadow: AppColors.lightShadowColor,
    shimmerBase: AppColors.lightShimmerBase,
    shimmerHighlight: AppColors.lightShimmerHighlight,
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.darkBackgroundColor,
    surface: AppColors.darkSurfaceColor,
    surfaceVariant: AppColors.darkSurfaceVariantColor,
    text: AppColors.whiteColor,
    textSecondary: AppColors.darkTextSecondaryColor,
    border: AppColors.darkBorderColor,
    accent: AppColors.darkAccentColor,
    shadow: Colors.white10,
    shimmerBase: AppColors.darkSurfaceColor,
    shimmerHighlight: AppColors.darkShimmerHighlight,
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? text,
    Color? textSecondary,
    Color? border,
    Color? accent,
    Color? shadow,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      shadow: shadow ?? this.shadow,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(
        shimmerHighlight,
        other.shimmerHighlight,
        t,
      )!,
    );
  }
}

/// `context.colors.text`, `context.colors.surface`, ...
extension AppPaletteContext on BuildContext {
  /// The palette of the active theme. Falls back to the built-in palette of
  /// the theme's brightness when a [ThemeData] without the extension is in
  /// scope (a bare `MaterialApp` in a widget test, for instance).
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
