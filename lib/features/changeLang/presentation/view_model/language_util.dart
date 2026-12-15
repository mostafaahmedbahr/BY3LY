import 'package:flutter/material.dart';

import '../../data/models/app_language.dart';

/// Pure, framework-free helpers for language selection, backed by
/// [AppLanguage]. Anything unsupported falls back to [AppLanguage.fallback].
class LanguageUtil {
  const LanguageUtil._();

  static final List<String> supported = List.unmodifiable(
    AppLanguage.values.map((language) => language.code),
  );

  static final String fallbackCode = AppLanguage.fallback.code;

  /// The locale for a saved [code], or the fallback locale when it is
  /// missing or unsupported.
  static Locale localeFromSaved(String? code) =>
      AppLanguage.fromCode(code).locale;

  /// True when [code] is one of the supported language codes.
  static bool isSupportedCode(String? code) =>
      AppLanguage.tryParse(code) != null;

  /// True when the locale is RTL.
  static bool isRtl(Locale locale) =>
      AppLanguage.fromCode(locale.languageCode).isRtl;

  /// Locale key of the language's name, so the view resolves it in the
  /// current UI language.
  static String displayNameKey(String localeCode) =>
      AppLanguage.fromCode(localeCode).nameKey;
}
