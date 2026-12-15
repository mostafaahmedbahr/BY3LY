import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/PaymentBalance/data/models/top_up_request.dart';
import 'package:by3ly/features/PaymentBalance/data/models/wallet_history_model.dart';
import 'package:by3ly/features/PaymentBalance/data/repos/wallet_repo_impl.dart';
import 'package:by3ly/features/PaymentBalance/presentation/views/payment_and_balance_view.dart';
import 'package:by3ly/features/addBalance/presentation/views/add_balance_view.dart';
import 'package:by3ly/features/packages/data/models/checkout_request.dart';
import 'package:by3ly/features/packages/data/models/packages_model.dart';
import 'package:by3ly/features/packages/data/models/payment_methods_model.dart';
import 'package:by3ly/features/packages/data/models/subscribe_package_model.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo_impl.dart';
import 'package:by3ly/features/profile/data/models/logout_model.dart';
import 'package:by3ly/features/profile/data/models/profile_data_model.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWalletRepo implements WalletRepoImpl {
  @override
  Future<Either<Failure, WalletHistoryModel>> getHistory() async =>
      right(WalletHistoryModel());

  @override
  Future<Either<Failure, GeneralModel>> topUp(TopUpRequest request) async =>
      right(GeneralModel(status: true));
}

class _FakePackagesRepo implements PackagesRepoImpl {
  @override
  Future<Either<Failure, PackagesModel>> getPackages() async =>
      right(PackagesModel());

  @override
  Future<Either<Failure, PaymentMethodsModel>> getPaymentMethods() async =>
      right(PaymentMethodsModel());

  @override
  Future<Either<Failure, SubscribePackageModel>> checkout(
    CheckoutRequest request,
  ) async => right(SubscribePackageModel());
}

class _FakeProfileRepo implements ProfileRepos {
  @override
  Future<Either<Failure, ProfileModel>> getProfileData() async =>
      right(ProfileModel());

  @override
  Future<Either<Failure, LogoutModel>> logout() async => right(LogoutModel());
}

Widget _testApp() {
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
      child: BlocProvider(
        create: (_) => ProfileCubit(_FakeProfileRepo()),
        child: Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const AddBalanceView(),
          ),
        ),
      ),
    ),
  );
}

Future<void> _resetRepos() async {
  if (getIt.isRegistered<WalletRepoImpl>()) {
    await getIt.unregister<WalletRepoImpl>();
  }
  if (getIt.isRegistered<PackagesRepoImpl>()) {
    await getIt.unregister<PackagesRepoImpl>();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() async {
    await _resetRepos();
    getIt.registerSingleton<WalletRepoImpl>(_FakeWalletRepo());
    getIt.registerSingleton<PackagesRepoImpl>(_FakePackagesRepo());
  });

  tearDown(_resetRepos);

  testWidgets('legacy add-balance entry opens the server-verified wallet', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    // The wallet screen has shimmer/animation loops — pump manually.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(PaymentAndBalanceView), findsOneWidget);
  });

  testWidgets('no placeholder manual-transfer details are shown', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pump(const Duration(seconds: 1));

    for (final placeholder in const [
      '+1234567890',
      '+0987654321',
      '+1122334455',
      '123456789023',
    ]) {
      expect(find.text(placeholder), findsNothing);
    }
  });
}
