import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/shared_widgets/fav_heart_button.dart';
import 'package:by3ly/core/shared_widgets/full_screen_gallery.dart';
import 'package:by3ly/core/shared_widgets/no_data_widget.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/features/fav/data/models/fav_model.dart';
import 'package:by3ly/features/fav/data/repos/fav_repos.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/lang/ar_lang.dart';
import 'package:by3ly/lang/en_lang.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/core_test_harness.dart';

String _t(Locale locale, String key) =>
    (locale.languageCode == 'ar' ? ArLang.ar : EnLang.en)[key] as String;

/// Favourites endpoint whose add/remove calls finish when the test says so.
///
/// Create [pending] inside the test body: a completer made outside the
/// widget test's fake-async zone never resumes the cubit.
class _ControlledFavRepos implements FavRepos {
  late Completer<Either<Failure, GeneralModel>> pending;

  @override
  Future<Either<Failure, FavDataModel>> getFavData() async =>
      Right(FavDataModel.fromJson({'status': true, 'data': {}}));

  @override
  Future<Either<Failure, GeneralModel>> addProductToFav({
    required int productId,
  }) => pending.future;

  @override
  Future<Either<Failure, GeneralModel>> removeProductFromFav({
    required int productId,
  }) => pending.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    installSecureStorageMock();
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
  });

  group('every locale and theme', () {
    for (final v in kLocaleThemeMatrix) {
      final name = describeVariant(v.locale, v.dark);

      testWidgets('$name: error widget shows a localized default and retries', (
        tester,
      ) async {
        var retries = 0;
        await pumpCoreWidget(
          tester,
          CustomErrorWidget(onTap: () => retries++),
          locale: v.locale,
          dark: v.dark,
        );

        final message = _t(v.locale, LocaleKeys.errorUnexpected);
        expect(find.text(message), findsOneWidget);
        expect(tester.getSize(find.byType(InkWell)).height, greaterThan(47));
        await tester.tap(find.text(message));
        expect(retries, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name: badges and views label are translated', (
        tester,
      ) async {
        await pumpCoreWidget(
          tester,
          const Column(
            children: [
              ProductBadges(isUrgent: true, featured: true),
              ProductViewsLabel(views: 604),
            ],
          ),
          locale: v.locale,
          dark: v.dark,
        );

        expect(find.text(_t(v.locale, LocaleKeys.urgent)), findsOneWidget);
        expect(
          find.text(_t(v.locale, LocaleKeys.distinguished)),
          findsOneWidget,
        );
        expect(
          find.text('604 ${_t(v.locale, LocaleKeys.views)}'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name: confirm dialog is fully translated', (tester) async {
        late BuildContext ctx;
        await pumpCoreWidget(
          tester,
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
          locale: v.locale,
          dark: v.dark,
        );

        final result = AppConfirmDialog.show(ctx, title: 'T', message: 'M');
        await tester.pumpAndSettle();
        expect(find.text(_t(v.locale, LocaleKeys.cancel)), findsOneWidget);
        expect(find.text(_t(v.locale, LocaleKeys.delete)), findsOneWidget);

        await tester.tap(find.text(_t(v.locale, LocaleKeys.delete)));
        await tester.pumpAndSettle();
        expect(await result, isTrue);
      });

      testWidgets('$name: text field text stays readable on its fill', (
        tester,
      ) async {
        await pumpCoreWidget(
          tester,
          CustomTextFormField(controller: TextEditingController(text: 'abc')),
          locale: v.locale,
          dark: v.dark,
        );

        final field = tester.widget<EditableText>(find.byType(EditableText));
        final fill = (v.dark ? AppPalette.dark : AppPalette.light).surface;
        final text = field.style.color!;
        final contrast =
            (fill.computeLuminance() + 0.05) / (text.computeLuminance() + 0.05);
        final ratio = contrast < 1 ? 1 / contrast : contrast;
        expect(ratio, greaterThan(4.5), reason: 'WCAG AA body text');
      });
    }
  });

  group('direction', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      final expected = locale.languageCode == 'ar' ? 'rtl' : 'ltr';
      testWidgets('${locale.languageCode} lays out $expected', (tester) async {
        await pumpCoreWidget(
          tester,
          Builder(builder: (context) => Text(Directionality.of(context).name)),
          locale: locale,
        );
        expect(find.text(expected), findsOneWidget);
      });
    }
  });

  group('CustomTextFormField', () {
    testWidgets('reserves no leading gutter when there is no prefix icon', (
      tester,
    ) async {
      await pumpCoreWidget(tester, const CustomTextFormField(hintText: 'h'));
      final decorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );
      expect(decorator.decoration.prefixIcon, isNull);
    });

    testWidgets('keeps a provided prefix icon', (tester) async {
      await pumpCoreWidget(
        tester,
        const CustomTextFormField(prefixIcon: Icon(Icons.search)),
      );
      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  group('NoDataWidget', () {
    testWidgets('shows its caption', (tester) async {
      await pumpCoreWidget(
        tester,
        const NoDataWidget(image: AppImages.serverErrorImage, text: 'Empty'),
      );
      expect(find.text('Empty'), findsOneWidget);
    });
  });

  group('theme', () {
    test('each theme carries its palette', () {
      expect(AppThemes.light.extension<AppPalette>(), AppPalette.light);
      expect(AppThemes.dark.extension<AppPalette>(), AppPalette.dark);
      expect(AppPalette.dark.text, AppColors.whiteColor);
      expect(AppPalette.light.text, AppColors.blackColor);
    });

    testWidgets('semantic colors and styles follow the active theme', (
      tester,
    ) async {
      final theme = ValueNotifier<ThemeData>(AppThemes.light);
      addTearDown(theme.dispose);
      late BuildContext captured;
      var builds = 0;

      await tester.pumpWidget(
        ValueListenableBuilder<ThemeData>(
          valueListenable: theme,
          builder: (_, value, _) => MaterialApp(
            theme: value,
            // Keeps the switch instant so the new colors are read at once.
            themeAnimationDuration: Duration.zero,
            // A const child: only its dependency on the theme can rebuild it.
            home: const _PaletteProbe(),
          ),
        ),
      );
      captured = tester.element(find.byType(_PaletteProbe));
      builds = _PaletteProbe.builds;
      expect(captured.colors.text, AppColors.blackColor);
      expect(
        AppStyles.textStyle20BoldGreen(captured).color,
        AppColors.mainColor,
      );

      theme.value = AppThemes.dark;
      await tester.pump();
      captured = tester.element(find.byType(_PaletteProbe));
      expect(_PaletteProbe.builds, greaterThan(builds));
      expect(captured.colors.text, AppColors.whiteColor);
      expect(
        AppStyles.textStyle20BoldGreen(captured).color,
        AppColors.darkAccentColor,
      );
    });

    testWidgets('falls back to the brightness palette without the extension', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const _PaletteProbe(),
        ),
      );
      final context = tester.element(find.byType(_PaletteProbe));
      expect(context.colors, AppPalette.dark);
    });

    test('theme data is built once', () {
      expect(identical(AppThemes.light, AppThemes.light), isTrue);
      expect(AppThemes.dark.brightness, Brightness.dark);
    });
  });

  group('FullScreenGallery', () {
    testWidgets('open() drops blank URLs and clamps the start index', (
      tester,
    ) async {
      late BuildContext ctx;
      await pumpCoreWidget(
        tester,
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      );

      unawaited(
        FullScreenGallery.open(
          ctx,
          images: const ['a.jpg', ' ', 'b.jpg'],
          initialIndex: 9,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('2 / 2'), findsOneWidget);
    });

    testWidgets('opens nothing when every URL is blank', (tester) async {
      late BuildContext ctx;
      await pumpCoreWidget(
        tester,
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      );
      await FullScreenGallery.open(ctx, images: const ['', '  ']);
      await tester.pump();
      expect(find.byType(FullScreenGallery), findsNothing);
    });
  });

  group('FavHeartButton', () {
    late _ControlledFavRepos repo;
    late FavCubit cubit;

    setUp(() {
      repo = _ControlledFavRepos();
      cubit = FavCubit(repo);
      addTearDown(cubit.close);
    });

    Widget provide(Widget child) =>
        BlocProvider<FavCubit>.value(value: cubit, child: child);

    testWidgets('flips instantly, then confirms with a toast', (tester) async {
      await pumpCoreWidget(
        tester,
        const Center(child: FavHeartButton(productId: 7)),
        wrappers: [provide],
      );
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      repo.pending = Completer();
      await tester.tap(find.byType(FavHeartButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      repo.pending.complete(Right(GeneralModel(status: true, message: 'ok')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.text('ok'), findsOneWidget);

      // Let the toast dismiss itself (its icon animates forever, so no
      // pumpAndSettle while it is visible).
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('reverts and reports the error when the request fails', (
      tester,
    ) async {
      await pumpCoreWidget(
        tester,
        const Center(child: FavHeartButton(productId: 7)),
        wrappers: [provide],
      );

      repo.pending = Completer();
      await tester.tap(find.byType(FavHeartButton));
      await tester.pump();
      repo.pending.complete(Left(ServerFailure('offline')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.text('offline'), findsOneWidget);
    });

    testWidgets('only the tapped product reacts', (tester) async {
      await pumpCoreWidget(
        tester,
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FavHeartButton(key: Key('a'), productId: 1),
            FavHeartButton(key: Key('b'), productId: 2),
          ],
        ),
        wrappers: [provide],
      );

      repo.pending = Completer();
      await tester.tap(find.byKey(const Key('a')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.descendant(
          of: find.byKey(const Key('b')),
          matching: find.byIcon(Icons.favorite_border),
        ),
        findsOneWidget,
      );
      repo.pending.complete(Right(GeneralModel(status: true)));
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('renders nothing without a product id', (tester) async {
      await pumpCoreWidget(
        tester,
        const FavHeartButton(productId: null),
        wrappers: [provide],
      );
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('MinimalHeart frames the heart in red once favourited', (
      tester,
    ) async {
      await pumpCoreWidget(
        tester,
        const Center(
          child: MinimalHeart(productId: 3, initialIsFavourite: true),
        ),
        wrappers: [provide],
      );

      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(MinimalHeart),
              matching: find.byType(Container),
            )
            .first,
      );
      final border = (box.decoration! as BoxDecoration).border! as Border;
      expect(border.top.color, AppColors.redColor);
      expect(
        tester.getSemantics(find.byType(FavHeartButton)).label,
        _t(const Locale('ar'), LocaleKeys.removerFromFav),
      );
    });
  });
}

/// Reads the palette in build, counting rebuilds.
class _PaletteProbe extends StatelessWidget {
  const _PaletteProbe();

  static int builds = 0;

  @override
  Widget build(BuildContext context) {
    builds++;
    return ColoredBox(color: context.colors.background);
  }
}
