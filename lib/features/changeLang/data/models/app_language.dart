import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter/widgets.dart';

/// The languages the app ships with: the single source of truth for codes,
/// native names, flags and the locale keys of their translated names.
enum AppLanguage {
  arabic(
    code: 'ar',
    nativeName: 'العربية',
    nameKey: LocaleKeys.arabicLang,
    flag: AppImages.arabicImage,
    accent: AppColors.mainColor,
  ),
  english(
    code: 'en',
    nativeName: 'English',
    nameKey: LocaleKeys.englishLang,
    flag: AppImages.englishImage,
    accent: AppColors.buttonColor,
  );

  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.nameKey,
    required this.flag,
    required this.accent,
  });

  /// ISO 639-1 code, also sent to the API as `Accept-Language`.
  final String code;

  /// The language's name written in itself, so it is readable whatever the
  /// current UI language is.
  final String nativeName;

  /// Locale key of the language's name in the current UI language.
  final String nameKey;

  final String flag;
  final Color accent;

  /// Used when nothing (or something unknown) was saved.
  static const AppLanguage fallback = AppLanguage.arabic;

  Locale get locale => Locale(code, '');

  bool get isRtl => this == AppLanguage.arabic;

  /// The language for [code] (trimmed, case-insensitive), or null when it is
  /// not supported.
  static AppLanguage? tryParse(String? code) {
    final normalized = code?.trim().toLowerCase();
    for (final language in values) {
      if (language.code == normalized) return language;
    }
    return null;
  }

  /// The language for [code], or [fallback] when it is not supported.
  static AppLanguage fromCode(String? code) => tryParse(code) ?? fallback;
}
