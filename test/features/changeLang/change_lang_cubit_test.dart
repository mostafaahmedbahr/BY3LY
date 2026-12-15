import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/features/changeLang/presentation/view_model/change_lang_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
  });

  group('initial state', () {
    test('falls back to Arabic when nothing is saved', () {
      expect(LanguageCubit().state.languageCode, 'ar');
    });

    test('restores the saved language', () async {
      await CacheHelper.saveData(key: StorageKeys.language, value: 'en');
      expect(LanguageCubit().state.languageCode, 'en');
    });

    test('falls back to Arabic for an unsupported saved value', () async {
      await CacheHelper.saveData(key: StorageKeys.language, value: 'fr');
      expect(LanguageCubit().state.languageCode, 'ar');
    });
  });

  group('changeLanguage', () {
    test('saves, clears caches, then applies and emits — in order', () async {
      final steps = <String>[];
      final cubit = LanguageCubit(
        clearLanguageScopedCaches: () => steps.add('clear'),
      );

      final changed = await cubit.changeLanguage(
        const Locale('en', ''),
        applyLocale: (locale) async {
          // The API interceptor must already see the new language here.
          steps.add('apply:${CacheHelper.getData(key: StorageKeys.language)}');
        },
      );

      expect(changed, isTrue);
      expect(steps, ['clear', 'apply:en']);
      expect(cubit.state.languageCode, 'en');
      expect(cubit.isChanging, isFalse);
    });

    test('ignores a second request while one is running', () async {
      var applied = 0;
      final gate = Completer<void>();
      final cubit = LanguageCubit(clearLanguageScopedCaches: () {});

      final first = cubit.changeLanguage(
        const Locale('en', ''),
        applyLocale: (_) {
          applied++;
          return gate.future;
        },
      );
      await pumpEventQueue();
      expect(cubit.isChanging, isTrue);

      final second = await cubit.changeLanguage(
        const Locale('ar', ''),
        applyLocale: (_) async => applied++,
      );
      expect(second, isFalse);

      gate.complete();
      expect(await first, isTrue);
      expect(applied, 1);
      expect(cubit.state.languageCode, 'en');
    });

    test('releases the guard when applying the locale fails', () async {
      final cubit = LanguageCubit(clearLanguageScopedCaches: () {});

      await expectLater(
        cubit.changeLanguage(
          const Locale('en', ''),
          applyLocale: (_) async => throw StateError('boom'),
        ),
        throwsStateError,
      );
      expect(cubit.isChanging, isFalse);
    });
  });
}
