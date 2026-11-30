import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/features/home/presentation/views/home_widgets/searchable_products_grid.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _harness(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    builder: (_, _) => EasyLocalization(
      startLocale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/lang',
      fallbackLocale: const Locale('en'),
      assetLoader: const CodegenLoader(),
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'isGuest': false});
    await CacheHelper.init();
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('see-all search filters its product list locally', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _harness(
        SearchableProductsGrid<String>(
          items: const ['آيفون 15 برو', 'سامسونج S24'],
          searchableText: (item) => [item],
          itemBuilder: (item) => Text(item),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('آيفون 15 برو'), findsOneWidget);
    expect(find.text('سامسونج S24'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'سامسونج');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();

    expect(find.text('سامسونج S24'), findsOneWidget);
    expect(find.text('آيفون 15 برو'), findsNothing);
  });
}
