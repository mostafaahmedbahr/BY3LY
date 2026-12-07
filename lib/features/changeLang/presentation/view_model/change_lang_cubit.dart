import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_services/local_services/cache_helper.dart';
import '../../../../core/utils/app_consts/storage_keys.dart';
import '../../../allCategories/presentation/view_model/all_categories_cubit.dart';
import '../../../allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import '../../../packages/presentation/view_model/packages_cubit.dart';
import 'language_util.dart';

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit() : super(_getSavedLocale());

  static Locale _getSavedLocale() {
    final savedLanguage = CacheHelper.getData(key: StorageKeys.language);
    if (savedLanguage is String) {
      return LanguageUtil.localeFromSaved(savedLanguage);
    }
    return const Locale('ar', '');
  }

  /// Persists the choice first so the next request (Dio interceptor)
  /// sends the new language, then updates the active locale.
  ///
  /// Session-wide caches that hold API names in the previous language
  /// (categories, sub-categories, payment methods) are dropped, so any
  /// screen opened afterwards fetches them in the new language instead
  /// of showing stale Arabic text.
  Future<void> changeLanguage(BuildContext context, Locale locale) async {
    final easyLocalization = EasyLocalization.of(context);
    // Persist first so the Dio interceptor sends the new language on the
    // re-fetch that happens right after switching.
    await CacheHelper.saveData(
      key: StorageKeys.language,
      value: locale.languageCode,
    );
    AllCategoriesCubit.clearCache();
    AllSubCategoriesCubit.clearCache();
    PackagesCubit.clearCache();
    await easyLocalization?.setLocale(locale);
    if (!isClosed) emit(locale);
  }
}
