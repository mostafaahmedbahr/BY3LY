import 'dart:io';

import 'package:by3ly/lang/ar_lang.dart';
import 'package:by3ly/lang/en_lang.dart';
import 'package:flutter_test/flutter_test.dart';

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

/// Values of `static const x = "x";` declared in locale_keys.dart.
Set<String> _declaredKeys() {
  final source = File('lib/lang/locale_keys.dart').readAsStringSync();
  return RegExp(
    r'''static const \w+\s*=\s*["']([^"']+)["']''',
  ).allMatches(source).map((m) => m.group(1)!).toSet();
}

/// Every `LocaleKeys.x` referenced from lib/core.
Set<String> _keysUsedByCore() {
  final used = <String>{};
  for (final file in Directory('lib/core').listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    used.addAll(
      RegExp(
        r'LocaleKeys\.(\w+)',
      ).allMatches(file.readAsStringSync()).map((m) => m.group(1)!),
    );
  }
  return used;
}

void main() {
  test('Arabic and English define exactly the same keys', () {
    final en = EnLang.en.keys.toSet();
    final ar = ArLang.ar.keys.toSet();
    expect(en.difference(ar), isEmpty, reason: 'missing in Arabic');
    expect(ar.difference(en), isEmpty, reason: 'missing in English');
  });

  test('every LocaleKeys constant has a translation', () {
    final declared = _declaredKeys();
    expect(declared, isNotEmpty);
    expect(declared.difference(EnLang.en.keys.toSet()), isEmpty);
    expect(declared.difference(ArLang.ar.keys.toSet()), isEmpty);
  });

  test('every key used by the core layer is translated in both languages', () {
    final used = _keysUsedByCore();
    expect(used, isNotEmpty);
    for (final key in used) {
      expect(EnLang.en[key], isA<String>(), reason: 'en: $key');
      expect(ArLang.ar[key], isA<String>(), reason: 'ar: $key');
      expect((EnLang.en[key] as String).trim(), isNotEmpty, reason: key);
      expect((ArLang.ar[key] as String).trim(), isNotEmpty, reason: key);
    }
  });

  test('English translations contain no Arabic text', () {
    final offending = {
      for (final entry in EnLang.en.entries)
        if (entry.value is String && _arabic.hasMatch(entry.value as String))
          entry.key: entry.value,
    };
    expect(offending, isEmpty);
  });
}
