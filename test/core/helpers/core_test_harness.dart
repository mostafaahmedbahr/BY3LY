import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every locale/theme pair a core widget must support.
const List<({Locale locale, bool dark})> kLocaleThemeMatrix = [
  (locale: Locale('ar'), dark: false),
  (locale: Locale('ar'), dark: true),
  (locale: Locale('en'), dark: false),
  (locale: Locale('en'), dark: true),
];

String describeVariant(Locale locale, bool dark) =>
    '${locale.languageCode}/${dark ? 'dark' : 'light'}';

/// Pumps [child] inside the app's real localization, theme and ScreenUtil
/// setup, and keeps [AppColors.isDark] in step the way MyApp does.
Future<void> pumpCoreWidget(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('ar'),
  bool dark = false,
  List<Widget Function(Widget child)> wrappers = const [],
}) async {
  final theme = dark ? AppThemes.dark : AppThemes.light;
  AppThemes.sync(theme);
  addTearDown(() => AppColors.isDark = false);

  Widget body = Scaffold(body: child);
  for (final wrap in wrappers) {
    body = wrap(body);
  }

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (_, _) => EasyLocalization(
        startLocale: locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        fallbackLocale: const Locale('en'),
        saveLocale: false,
        assetLoader: const CodegenLoader(),
        child: Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: body,
          ),
        ),
      ),
    ),
  );
  // EasyLocalization loads its translations asynchronously.
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

/// In-memory stand-in for the flutter_secure_storage platform channel.
/// Returns the backing map; the mock is removed after the test.
Map<String, String> installSecureStorageMock() {
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final values = <String, String>{};
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    final args = call.arguments;
    final key = args is Map ? args['key'] as String? : null;
    switch (call.method) {
      case 'read':
        return values[key];
      case 'write':
        values[key!] = (args as Map)['value'] as String;
        return null;
      case 'delete':
        values.remove(key);
        return null;
      case 'deleteAll':
        values.clear();
        return null;
      case 'readAll':
        return values;
      case 'containsKey':
        return values.containsKey(key);
      default:
        return null;
    }
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return values;
}
