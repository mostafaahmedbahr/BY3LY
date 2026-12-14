import 'package:flutter/material.dart';

/// Design tokens: every color the app uses is defined here.
///
/// Brand constants never change with the theme. Semantic getters (`text`,
/// `surface`, ...) resolve to the light or dark shade through [isDark].
class AppColors {
  const AppColors._();

  // Brand.
  static const Color mainColor = Color(0xff0E8565);
  static const Color secondColor = Color(0xff279275);
  static const Color greyColor = Color(0xff7A7A7A);
  static const Color grey2Color = Color(0xffF8F8F8);
  static const Color redColor = Color(0xffC21919);
  static const Color yellowColor = Color(0xffFAB043);
  static const Color buttonColor = Color(0xff0D4B74);
  static const Color darkMainColor = Color(0xff1F2937);
  static const Color blueColor = Color(0xff60A0FF);
  static const Color blackColor = Colors.black87;
  static const Color whiteColor = Colors.white;

  // "Featured" product badge: dark brown keeps the label readable on yellow.
  static const Color featuredColor = Color(0xffF5B301);
  static const Color onFeaturedColor = Color(0xff3D2B00);

  // Light palette.
  static const Color lightBorderColor = Color(0xffD0D0D0);
  static const Color lightDividerColor = Color(0xffE5E7EB);
  static const Color lightShadowColor = Color(0x330E8565);
  static const Color lightShimmerBase = Color(0xffECEFF1);
  static const Color lightShimmerHighlight = Color(0xffFAFBFC);

  // Dark palette.
  static const Color darkBackgroundColor = Color(0xff0F172A);
  static const Color darkSurfaceColor = Color(0xff1E293B);
  static const Color darkSurfaceVariantColor = Color(0xff273449);
  static const Color darkTextSecondaryColor = Color(0xff9CA3AF);
  static const Color darkBorderColor = Color(0xff334155);
  static const Color darkAccentColor = Color(0xff34D399);
  static const Color darkShimmerHighlight = Color(0xff2C3A50);

  /// Whether the dark theme is currently active.
  ///
  /// [AppThemes] keeps this value in sync with the active [ThemeData], so the
  /// semantic colors below always resolve to the right shade. It lets widgets
  /// use theme-aware colors without needing a [BuildContext].
  static bool isDark = false;

  /// Page / scaffold background.
  static Color get background => isDark ? darkBackgroundColor : whiteColor;

  /// Cards, inputs, dialogs and other elevated surfaces.
  static Color get surface => isDark ? darkSurfaceColor : whiteColor;

  /// Slightly tinted surface used for chips and secondary cards.
  static Color get surfaceVariant =>
      isDark ? darkSurfaceVariantColor : grey2Color;

  /// Primary text / icon color.
  static Color get text => isDark ? whiteColor : blackColor;

  /// Secondary text (hints, captions).
  static Color get textSecondary => isDark ? darkTextSecondaryColor : greyColor;

  /// Borders and dividers.
  static Color get border => isDark ? darkBorderColor : lightBorderColor;

  /// Brand color tuned for contrast on the current background.
  static Color get accent => isDark ? darkAccentColor : mainColor;

  /// Shadow color that stays visible on both themes.
  static Color get shadow => isDark ? Colors.white10 : lightShadowColor;

  /// Skeleton-loader colors.
  static Color get shimmerBase => isDark ? darkSurfaceColor : lightShimmerBase;
  static Color get shimmerHighlight =>
      isDark ? darkShimmerHighlight : lightShimmerHighlight;
}
