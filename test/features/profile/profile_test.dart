import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/features/profile/data/models/logout_model.dart';
import 'package:by3ly/features/profile/data/models/profile_data_model.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_states.dart';
import 'package:by3ly/features/profile/presentation/views/profile_view.dart';
import 'package:by3ly/features/profile/presentation/views/profile_widgets/profile_view_body.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:dartz/dartz.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final Map<String, dynamic> _profileJson = {
  'status': 'true', // stringy status — must be coerced
  'message': 'ok',
  'data': {
    'isActive': 1,
    'requires_otp': '0',
    'user': {
      'id': '7',
      'name': 'أحمد محمود',
      'email': 'ahmed@mail.com',
      'phone': '01012345678',
      'age': '28',
      'image': 'u.png',
      'token': 'tok',
      'wallet_balance': '1500',
      'wallet_currency': 'EGP',
      'payment_available': '1',
      'center_id': '2',
      'city_id': '3',
      'cityName': 'القاهرة',
      'centerName': 'ناصر',
      'created_at': '2026-01-01',
      'subscription_package': {
        'id': '4',
        'code': 'pro',
        'name': 'PRO',
        'description': 'شهري',
        'price': '199',
        'currency': 'EGP',
        'duration_days': '30',
        'ads_limit': '50',
        'features': ['مميز 1', 'مميز 2'],
      },
    },
  },
};

class FakeProfileRepos implements ProfileRepos {
  int getProfileCalls = 0;
  int logoutCalls = 0;
  bool shouldFail = false;

  /// What the next fetches return; [_profileJson] by default.
  Map<String, dynamic> profileJson = _profileJson;

  /// When set, fetches wait for it instead of answering at once.
  Completer<void>? gate;

  @override
  Future<Either<Failure, ProfileModel>> getProfileData() async {
    getProfileCalls++;
    await gate?.future;
    if (shouldFail) return Left(ServerFailure('fetch failed'));
    return Right(ProfileModel.fromJson(Map<String, dynamic>.from(profileJson)));
  }

  @override
  Future<Either<Failure, LogoutModel>> logout() async {
    logoutCalls++;
    if (shouldFail) return Left(ServerFailure('logout failed'));
    return Right(
      LogoutModel.fromJson({'status': true, 'number': 1, 'message': 'bye'}),
    );
  }
}

/// Simulates an unexpected throw from the data layer (e.g. a network error
/// that escapes the repo's error folding). Logout must still clear locally.
class ThrowingLogoutRepos extends FakeProfileRepos {
  @override
  Future<Either<Failure, LogoutModel>> logout() async {
    throw Exception('offline');
  }
}

Map<String, dynamic> _profileWithUser(Map<String, dynamic> changes) => {
  'status': true,
  'data': {
    'user': {...(_profileJson['data'] as Map)['user'] as Map, ...changes},
  },
};

Widget _harness({
  required Widget child,
  List<BlocProvider> providers = const [],
  Map<String, WidgetBuilder> routes = const {},
}) {
  return ThemeProvider(
    initTheme: AppThemes.light,
    duration: const Duration(milliseconds: 100),
    builder: (_, theme) => ScreenUtilInit(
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
          builder: (context) {
            final app = MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              theme: theme,
              home: Scaffold(body: child),
              routes: routes,
            );
            return providers.isEmpty
                ? app
                : MultiBlocProvider(providers: providers, child: app);
          },
        ),
      ),
    ),
  );
}

Future<void> flush() => Future<void>.delayed(Duration.zero);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    const secureChannel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureChannel, (call) async => null);
  });

  setUp(() {
    CacheTokenManger.userToken = null;
    CacheHelper.saveData(key: 'isGuest', value: false);
  });

  tearDownAll(() {
    CacheHelper.saveData(key: 'isGuest', value: false);
    CacheTokenManger.userToken = null;
  });

  group('ProfileModel parsing', () {
    test('full envelope with coercion', () {
      final model = ProfileModel.fromJson(_profileJson);
      expect(model.status, isTrue);
      expect(model.data!.isActive, isTrue);
      expect(model.data!.requiresOtp, isFalse);

      final user = model.data!.user!;
      expect(user.id, 7);
      expect(user.name, 'أحمد محمود');
      expect(user.walletBalance, 1500);
      expect(user.paymentAvailable, isTrue);
      expect(user.isPaymentAvailable, isTrue);
      expect(user.toJson()['payment_available'], isTrue);
      expect(user.centerId, 2);
      expect(user.cityId, 3);

      final pkg = user.subscriptionPackage!;
      expect(pkg.id, 4);
      expect(pkg.price, 199);
      expect(pkg.durationDays, 30);
      expect(pkg.adsLimit, 50);
      expect(pkg.features, ['مميز 1', 'مميز 2']);
    });

    test('payment_available off is respected, missing keeps payments on', () {
      final base = (_profileJson['data'] as Map)['user'] as Map;
      final off = ProfileModel.fromJson({
        'status': true,
        'data': {
          'user': {...base, 'payment_available': 0},
        },
      });
      expect(off.data!.user!.paymentAvailable, isFalse);
      expect(off.data!.user!.isPaymentAvailable, isFalse);

      final withoutField = Map<String, dynamic>.from(base)
        ..remove('payment_available');
      final missing = ProfileModel.fromJson({
        'status': true,
        'data': {'user': withoutField},
      });
      expect(missing.data!.user!.paymentAvailable, isNull);
      expect(missing.data!.user!.isPaymentAvailable, isTrue);
    });

    test('tolerates non-map data / user / package payloads', () {
      final model = ProfileModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {'user': 42, 'isActive': 'true'},
      });
      expect(model.data, isNotNull);
      expect(model.data!.user, isNull);
      expect(model.data!.isActive, isTrue);

      final model2 = ProfileModel.fromJson({'status': 1, 'data': 'oops'});
      expect(model2.data, isNull);
    });

    test('package features of mixed types become strings', () {
      final model = ProfileModel.fromJson({
        'status': true,
        'data': {
          'user': {
            ...(_profileJson['data'] as Map)['user'] as Map,
            'subscription_package': {
              'id': 1,
              'name': 'Basic',
              'price': 100,
              'features': [1, 'raw', true],
            },
          },
        },
      });
      expect(model.data!.user!.subscriptionPackage!.features, [
        '1',
        'raw',
        'true',
      ]);
    });

    test('logout envelope coerces scalars', () {
      final logout = LogoutModel.fromJson({
        'status': '1',
        'number': '9',
        'message': 'ok',
      });
      expect(logout.status, isTrue);
      expect(logout.number, 9);
    });
  });

  group('ProfileCubit', () {
    late FakeProfileRepos repo;
    late ProfileCubit cubit;
    late List<ProfileStates> events;
    late StreamSubscription<ProfileStates> sub;

    void start(FakeProfileRepos fake) {
      repo = fake;
      cubit = ProfileCubit(repo);
      events = [];
      sub = cubit.stream.listen(events.add);
    }

    setUp(() => start(FakeProfileRepos()));

    tearDown(() async {
      await sub.cancel();
      await cubit.close();
    });

    test('initial state is ProfileInitialState', () {
      expect(cubit.state, isA<ProfileInitialState>());
      expect(cubit.user, isNull);
    });

    test('getProfile success emits Loading then Loaded', () async {
      await cubit.getProfile();
      await flush();

      expect(repo.getProfileCalls, 1);
      expect(events, [isA<ProfileLoadingState>(), isA<ProfileLoadedState>()]);
      expect(cubit.user?.name, 'أحمد محمود');
    });

    test('getProfile failure emits Loading then Error', () async {
      repo.shouldFail = true;
      await cubit.getProfile();
      await flush();

      expect(events.first, isA<ProfileLoadingState>());
      expect((events.last as ProfileErrorState).error, 'fetch failed');
      expect(cubit.profileModel, isNull);
    });

    test('a status:false envelope is an error and is not stored', () async {
      repo.profileJson = {'status': false, 'message': 'blocked'};
      await cubit.getProfile();
      await flush();

      expect((events.last as ProfileErrorState).error, 'blocked');
      expect(cubit.profileModel, isNull);
    });

    test('a failed refetch keeps the last profile', () async {
      await cubit.getProfile();
      await flush();
      repo.shouldFail = true;
      await cubit.getProfile();
      await flush();
      await cubit.refreshProfileSilently();
      await flush();

      expect(events.last, isA<ProfileErrorState>());
      expect(cubit.user?.name, 'أحمد محمود');
    });

    test('concurrent getProfile calls share one request', () async {
      repo.gate = Completer<void>();
      final first = cubit.getProfile();
      final second = cubit.getProfile();
      cubit.loadIfNeeded();
      repo.gate!.complete();
      await Future.wait([first, second]);
      await flush();

      expect(repo.getProfileCalls, 1);
      expect(events.whereType<ProfileLoadingState>(), hasLength(1));
    });

    test('loadIfNeeded skips a loaded profile', () async {
      cubit.loadIfNeeded();
      await Future<void>.delayed(Duration.zero);
      cubit.loadIfNeeded();
      await Future<void>.delayed(Duration.zero);

      expect(repo.getProfileCalls, 1);
    });

    test('refreshProfileSilently emits no loading state', () async {
      await cubit.refreshProfileSilently();
      await flush();

      expect(events, [isA<ProfileLoadedState>()]);
    });

    test('paymentsEnabled follows payment_available', () async {
      expect(cubit.paymentsEnabled, isTrue);
      repo.profileJson = _profileWithUser({'payment_available': 0});
      await cubit.getProfile();
      await flush();
      expect(cubit.paymentsEnabled, isFalse);
    });

    test('clearProfile drops the profile', () async {
      await cubit.getProfile();
      await flush();
      cubit.clearProfile();

      expect(cubit.profileModel, isNull);
      expect(cubit.state, isA<ProfileInitialState>());
    });

    test('logout success clears the session', () async {
      await CacheHelper.saveData(key: 'email', value: 'ahmed@mail.com');
      await CacheHelper.saveData(key: StorageKeys.fcmToken, value: 'fcm-token');
      await CacheHelper.saveData(key: 'isActive', value: true);
      CacheTokenManger.userToken = 'tok';
      await cubit.getProfile();
      await flush();
      events.clear();

      await cubit.logout();

      await flush();

      expect(repo.logoutCalls, 1);
      expect(events.first, isA<ProfileLoggingOutState>());
      final done = events.last as ProfileLoggedOutState;
      expect(done.confirmedByServer, isTrue);
      expect(done.message, 'bye');
      expect(CacheTokenManger.userToken, isNull);
      expect(CacheHelper.getData(key: 'email'), isNull);
      expect(CacheHelper.getData(key: StorageKeys.fcmToken), isNull);
      expect(CacheHelper.getData(key: 'isActive'), isNull);
      expect(cubit.profileModel, isNull);
    });

    test('a failed server logout still clears the session', () async {
      await CacheHelper.saveData(key: 'email', value: 'ahmed@mail.com');
      await CacheHelper.saveData(key: StorageKeys.isGuest, value: true);
      CacheTokenManger.userToken = 'tok';
      await cubit.getProfile();
      await flush();
      // Fail only the server logout, not the profile fetch above.
      repo.shouldFail = true;
      events.clear();

      await cubit.logout();

      await flush();

      expect(repo.logoutCalls, 1);
      expect(events.first, isA<ProfileLoggingOutState>());
      final done = events.last as ProfileLoggedOutState;
      expect(done.confirmedByServer, isFalse);
      expect(done.serverError, 'logout failed');
      expect(CacheTokenManger.userToken, isNull);
      expect(CacheHelper.getData(key: 'email'), isNull);
      expect(CacheHelper.getData(key: StorageKeys.isGuest), isNull);
      expect(cubit.profileModel, isNull);
    });

    test('logout clears the session even if the server call throws', () async {
      await sub.cancel();
      await cubit.close();
      start(ThrowingLogoutRepos());
      CacheTokenManger.userToken = 'tok';

      await cubit.logout();

      await flush();

      expect(events.first, isA<ProfileLoggingOutState>());
      expect((events.last as ProfileLoggedOutState).confirmedByServer, isFalse);
      expect(CacheTokenManger.userToken, isNull);
    });

    test('a second logout while one runs is ignored', () async {
      await Future.wait([cubit.logout(), cubit.logout()]);
      await flush();

      expect(repo.logoutCalls, 1);
    });

    test('a fetch that ends after logout does not restore the user', () async {
      repo.gate = Completer<void>();
      final fetch = cubit.getProfile();
      await cubit.logout();
      await flush();
      repo.gate!.complete();
      await fetch;
      await flush();

      expect(cubit.profileModel, isNull);
      expect(cubit.state, isA<ProfileLoggedOutState>());
    });
  });

  group('Profile widgets', () {
    Future<Widget> bodyWithProfile() async {
      final cubit = ProfileCubit(FakeProfileRepos());
      await cubit.getProfile();
      return _harness(
        providers: [BlocProvider<ProfileCubit>.value(value: cubit)],
        child: const ProfileViewBody(),
      );
    }

    testWidgets('header shows the user name and phone', (tester) async {
      await tester.pumpWidget(await bodyWithProfile());
      await _settle(tester);

      expect(find.text('أحمد محمود'), findsWidgets);
      expect(find.text('01012345678'), findsOneWidget);
    });

    testWidgets('quick actions row renders the three shortcuts', (
      tester,
    ) async {
      await tester.pumpWidget(await bodyWithProfile());
      await _settle(tester);

      expect(find.text('الدفع والرصيد'), findsOneWidget);
      expect(find.text('المفضلة'), findsOneWidget);
      // Statistics is paused for now (hidden from the quick actions row).
      expect(find.text('إحصائيات'), findsNothing);
      expect(find.text('المقارنة'), findsOneWidget);
    });

    testWidgets('logout CTA opens the confirm dialog and cancel closes it', (
      tester,
    ) async {
      // Taller surface so the Sign-out CTA fits on screen (the body is
      // a long settings ListView and tapping off-screen would be a miss).
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(await bodyWithProfile());
      await _settle(tester);

      await tester.tap(find.text('تسجيل الخروج').first);
      await _settle(tester);

      expect(find.text('تأكيد تسجيل الخروج'), findsOneWidget);

      await tester.tap(find.text('إلغاء'));
      await _settle(tester);

      expect(find.text('تأكيد تسجيل الخروج'), findsNothing);
    });

    testWidgets('failed server logout still navigates to login', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = FakeProfileRepos();
      final cubit = ProfileCubit(repo);
      await cubit.getProfile();
      CacheTokenManger.userToken = 'tok';

      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<ProfileCubit>.value(value: cubit)],
          routes: {
            Routes.loginView: (_) =>
                const Scaffold(body: Text('LOGIN_REACHED')),
          },
          child: const ProfileViewBody(),
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('تسجيل الخروج').first);
      await _settle(tester);
      expect(find.text('تأكيد تسجيل الخروج'), findsOneWidget);

      // Simulate an unreachable server when confirming the logout.
      repo.shouldFail = true;
      await tester.tap(find.text('تسجيل الخروج').last);
      await _settle(tester);

      expect(repo.logoutCalls, 1);
      expect(CacheTokenManger.userToken, isNull);
      expect(find.text('LOGIN_REACHED'), findsOneWidget);
    });

    testWidgets('payment shortcut is hidden when payments are off', (
      tester,
    ) async {
      final repo = FakeProfileRepos()
        ..profileJson = _profileWithUser({'payment_available': 0});
      final cubit = ProfileCubit(repo);
      await cubit.getProfile();
      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<ProfileCubit>.value(value: cubit)],
          child: const ProfileViewBody(),
        ),
      );
      await _settle(tester);

      expect(find.text('الدفع والرصيد'), findsNothing);
      expect(find.text('المفضلة'), findsOneWidget);
    });

    testWidgets('a failed first load shows the error and retries', (
      tester,
    ) async {
      final repo = FakeProfileRepos()..shouldFail = true;
      final cubit = ProfileCubit(repo);
      await cubit.getProfile();
      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<ProfileCubit>.value(value: cubit)],
          child: const ProfileViewBody(),
        ),
      );
      await _settle(tester);
      expect(find.text('fetch failed'), findsOneWidget);

      repo.shouldFail = false;
      await tester.tap(
        find.descendant(
          of: find.byType(CustomErrorWidget),
          matching: find.byType(InkWell),
        ),
      );
      await _settle(tester);

      expect(repo.getProfileCalls, 2);
      expect(find.text('أحمد محمود'), findsWidgets);
    });

    testWidgets('guest mode shows the guest placeholder', (tester) async {
      await CacheHelper.saveData(key: 'isGuest', value: true);
      await tester.pumpWidget(_harness(child: const ProfileView()));
      await _settle(tester);

      expect(find.text('أنت تتصفح كزائر'), findsOneWidget);
      expect(find.text('أحمد محمود'), findsNothing);

      await CacheHelper.saveData(key: 'isGuest', value: false);
    });
  });
}
