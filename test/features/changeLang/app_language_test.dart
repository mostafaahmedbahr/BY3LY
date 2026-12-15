import 'package:by3ly/features/changeLang/data/models/app_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('codes are unique', () {
    final codes = AppLanguage.values.map((l) => l.code).toList();
    expect(codes.toSet().length, codes.length);
  });

  test('tryParse normalizes and rejects unknown codes', () {
    expect(AppLanguage.tryParse(' EN '), AppLanguage.english);
    expect(AppLanguage.tryParse('ar'), AppLanguage.arabic);
    expect(AppLanguage.tryParse('fr'), isNull);
    expect(AppLanguage.tryParse(null), isNull);
  });

  test('fromCode falls back to Arabic', () {
    expect(AppLanguage.fromCode('xx'), AppLanguage.fallback);
    expect(AppLanguage.fallback, AppLanguage.arabic);
  });

  test('only Arabic is RTL', () {
    expect(AppLanguage.arabic.isRtl, isTrue);
    expect(AppLanguage.english.isRtl, isFalse);
  });
}
