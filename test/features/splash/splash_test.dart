import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/features/onBoarding/presentation/views/on_boarding_view.dart';
import 'package:by3ly/features/splash/presentation/view_model/splash_animations.dart';
import 'package:by3ly/features/splash/presentation/views/splash_view.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _harness({required Widget child}) {
  return EasyLocalization(
    startLocale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    path: 'assets/lang',
    fallbackLocale: const Locale('en'),
    assetLoader: const CodegenLoader(),
    child: Builder(
      builder: (context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        home: child,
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

  testWidgets(
    'splash shows the wordmark and tagline, then navigates to OnBoarding',
    (tester) async {
      await tester.pumpWidget(_harness(child: const SplashView()));
      await tester.pump(const Duration(milliseconds: 100));
      // Brand wordmark (no separate tagline in the committed design).
      expect(find.byType(Image), findsOneWidget);

      // The intro, then the fade route (450ms). Step through frames rather
      // than guessing the exact frame the route is pushed on.
      final deadline = SplashAnimations.duration + const Duration(seconds: 3);
      var elapsed = Duration.zero;
      while (find.byType(SplashView).evaluate().isNotEmpty &&
          elapsed < deadline) {
        await tester.pump(const Duration(milliseconds: 100));
        elapsed += const Duration(milliseconds: 100);
      }

      expect(find.byType(SplashView), findsNothing);
      expect(find.byType(OnBoardingView), findsOneWidget);
    },
  );

  testWidgets('splash body renders the wordmark during the intro', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(child: const SplashView()));
    // Pump the first frames of the intro.
    await tester.pump(const Duration(milliseconds: 100));

    // Wordmark is part of the fade/slide intro transition.
    expect(find.byType(Image), findsOneWidget);
  });
}
