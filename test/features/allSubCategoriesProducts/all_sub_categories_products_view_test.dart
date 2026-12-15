import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/view_model/all_sub_categories_products_cubit.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_widgets/all_sub_categories_products_view_body.dart';
import 'package:by3ly/features/fav/data/models/fav_model.dart';
import 'package:by3ly/features/fav/data/repos/fav_repos.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'all_sub_categories_products_cubit_test.dart';

class _FakeFavRepos implements FavRepos {
  @override
  Future<Either<Failure, FavDataModel>> getFavData() async => Right(
    FavDataModel.fromJson({
      'status': true,
      'message': 'ok',
      'data': {'favourites': const []},
    }),
  );

  @override
  Future<Either<Failure, GeneralModel>> addProductToFav({
    required int productId,
  }) async => Right(GeneralModel(status: true));

  @override
  Future<Either<Failure, GeneralModel>> removeProductFromFav({
    required int productId,
  }) async => Right(GeneralModel(status: true));
}

Widget _harness(AllSubCategoriesProductsCubit cubit) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => EasyLocalization(
      startLocale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/lang',
      fallbackLocale: const Locale('en'),
      assetLoader: const CodegenLoader(),
      child: Builder(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider<FavCubit>(
              create: (_) => FavCubit(_FakeFavRepos())..getFavData(),
            ),
            BlocProvider<AllSubCategoriesProductsCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const Scaffold(body: AllSubCategoriesProductsViewBody()),
          ),
        ),
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'isGuest': false});
    await CacheHelper.init();
  });

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('shows the loaded products and the counter', (tester) async {
    tallScreen(tester);
    final cubit = AllSubCategoriesProductsCubit(
      FakeAllSubCategoriesProductsRepos(),
      subCategoryId: 11,
    );
    await tester.runAsync(cubit.fetch);

    await tester.pumpWidget(_harness(cubit));
    await _settle(tester);

    expect(find.text('آيفون'), findsOneWidget);
    expect(find.text('سامسونج'), findsOneWidget);
    expect(find.textContaining('(2)'), findsOneWidget);
  });

  testWidgets('typing a query filters the grid locally', (tester) async {
    tallScreen(tester);
    final cubit = AllSubCategoriesProductsCubit(
      FakeAllSubCategoriesProductsRepos(),
      subCategoryId: 11,
    );
    await tester.runAsync(cubit.fetch);

    await tester.pumpWidget(_harness(cubit));
    await _settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'سامسونج');
    await _settle(tester);

    expect(find.text('سامسونج'), findsWidgets);
    expect(find.text('آيفون'), findsNothing);
  });

  testWidgets('an active type filter shows a removable chip', (tester) async {
    tallScreen(tester);
    final repo = FakeAllSubCategoriesProductsRepos();
    final cubit = AllSubCategoriesProductsCubit(repo, subCategoryId: 11);
    await tester.runAsync(() async {
      cubit.applyFilter(const ProductsFilter(type: 'هاتف'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });

    await tester.pumpWidget(_harness(cubit));
    await _settle(tester);

    // Only the phone matches; the chip and the grid card both show "هاتف".
    expect(find.text('آيفون'), findsOneWidget);
    expect(find.text('سامسونج'), findsNothing);
    expect(find.byType(Chip), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await _settle(tester);

    expect(cubit.filter.isEmpty, isTrue);
    expect(find.byType(Chip), findsNothing);
    expect(find.text('سامسونج'), findsOneWidget);
  });

  testWidgets('a failed first load shows the error view', (tester) async {
    tallScreen(tester);
    final repo = FakeAllSubCategoriesProductsRepos()..shouldFail = true;
    final cubit = AllSubCategoriesProductsCubit(repo, subCategoryId: 11);
    await tester.runAsync(cubit.fetch);

    await tester.pumpWidget(_harness(cubit));
    await _settle(tester);

    expect(find.text('fetch failed'), findsOneWidget);
  });
}
