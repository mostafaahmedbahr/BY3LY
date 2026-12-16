import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_services/local_services/cache_helper.dart';
import '../../../../core/utils/app_consts/storage_keys.dart';
import '../../../allCategories/presentation/view_model/all_categories_cubit.dart';
import '../../../allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import '../../../packages/presentation/view_model/packages_cubit.dart';
import 'language_util.dart';

/// Applies a locale to the UI (in the app: `context.setLocale`).
typedef LocaleApplier = Future<void> Function(Locale locale);

/// Holds the saved app language and runs a language switch in the order the
/// app needs it.
class LanguageCubit extends Cubit<Locale> {
  LanguageCubit({VoidCallback? clearLanguageScopedCaches})
    : _clearLanguageScopedCaches =
          clearLanguageScopedCaches ?? _clearSessionCaches,
      super(savedLocale());

  final VoidCallback _clearLanguageScopedCaches;

  bool _isChanging = false;

  /// True while a switch is in progress; further requests are ignored.
  bool get isChanging => _isChanging;

  /// The locale saved by the last switch, or the fallback locale.
  static Locale savedLocale() {
    final saved = CacheHelper.getData(key: StorageKeys.language);
    return LanguageUtil.localeFromSaved(saved is String ? saved : null);
  }

  /// Switches the app to [locale]. Returns false when another switch is
  /// already running (double taps), true once the new locale is active.
  ///
  /// The order matters:
  ///  1. persist the code, so the Dio interceptor sends the new language on
  ///     every request from now on;
  ///  2. drop session caches that hold API names in the old language
  ///     (categories, sub-categories, payment methods);
  ///  3. apply the locale to the UI, then emit it.
  Future<bool> changeLanguage(
    Locale locale, {
    required LocaleApplier applyLocale,
  }) async {
    if (_isChanging) return false;
    _isChanging = true;
    try {
      await CacheHelper.saveData(
        key: StorageKeys.language,
        value: locale.languageCode,
      );
      _clearLanguageScopedCaches();
      await applyLocale(locale);
      if (!isClosed) emit(locale);
      return true;
    } finally {
      _isChanging = false;
    }
  }

  static void _clearSessionCaches() {
    AllCategoriesCubit.clearCache();
    AllSubCategoriesCubit.clearCache();
    PackagesCubit.clearCache();
  }
}
