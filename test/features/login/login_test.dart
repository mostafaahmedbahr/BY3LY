import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/features/login/data/models/login_model.dart';
import 'package:by3ly/features/login/data/models/login_request.dart';
import 'package:by3ly/features/login/data/repos/login_repo.dart';
import 'package:by3ly/features/login/presentation/view_model/login_cubit.dart';
import 'package:by3ly/features/login/presentation/view_model/login_states.dart';
import 'package:by3ly/features/login/presentation/views/login_view.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLoginRepo implements LoginRepo {
  FakeLoginRepo({
    this.shouldFail = false,
    this.isActive = true,
    this.status = true,
    this.message = 'ok',
    this.email = 'a@b.com',
  });

  final bool shouldFail;
  final bool isActive;
  final bool status;
  final String message;
  final String? email;

  int calls = 0;
  int resetCalls = 0;
  LoginRequest? lastRequest;
  bool resetShouldFail = false;

  @override
  Future<Either<Failure, LoginModel>> login(LoginRequest request) async {
    calls++;
    lastRequest = request;
    if (shouldFail) return Left(ServerFailure('offline'));
    return Right(
      LoginModel.fromJson({
        'status': status,
        'message': message,
        'data': {
          'isActive': isActive,
          'requires_otp': !isActive,
          'user': {
            'id': 5,
            'name': 'Ahmed',
            'email': email,
            'phone': request.phone,
            'token': 'tok-1',
          },
        },
      }),
    );
  }

  @override
  Future<Either<Failure, String>> resetPassword({required String email}) async {
    resetCalls++;
    if (resetShouldFail) return Left(ServerFailure('no such email'));
    return const Right('sent');
  }
}

const _request = LoginRequest(
  phone: '01000000000',
  password: '12345678',
  deviceToken: 'dev-token',
);

Widget _harness({required LoginCubit cubit}) {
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
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
              BlocProvider<LoginCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              theme: theme,
              routes: {
                Routes.otpView: (context) => Scaffold(
                  body: Center(
                    child: Text(
                      'otp:${ModalRoute.of(context)!.settings.arguments}',
                    ),
                  ),
                ),
                Routes.layoutView: (_) =>
                    const Scaffold(body: Center(child: Text('layout-screen'))),
              },
              home: const LoginView(),
            ),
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

void _tallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1500);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    await EasyLocalization.ensureInitialized();
    const secureChannel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureChannel, (call) async => null);
  });

  setUp(() async {
    CacheTokenManger.userToken = null;
    await CacheHelper.removeData(key: StorageKeys.email);
  });

  tearDown(() {
    CacheTokenManger.userToken = null;
  });

  group('LoginModel parsing', () {
    test('full envelope parses', () {
      final model = LoginModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'isActive': true,
          'requires_otp': false,
          'user': {'id': 5, 'name': 'Ahmed', 'token': 'tok-1', 'age': '30'},
        },
      });
      expect(model.status, isTrue);
      expect(model.data?.isActive, isTrue);
      expect(model.data?.requiresOtp, isFalse);
      expect(model.data?.user?.id, 5);
      expect(model.data?.user?.age, 30);
    });

    test('status 1/"1" parse as true', () {
      expect(LoginModel.fromJson({'status': 1}).status, isTrue);
      expect(LoginModel.fromJson({'status': '1'}).status, isTrue);
      expect(LoginModel.fromJson({'status': 0}).status, isFalse);
    });

    test('numeric ids arriving as strings still parse', () {
      final model = LoginModel.fromJson({
        'status': true,
        'data': {
          'user': {'id': '12', 'center_id': '3', 'city_id': 5},
        },
      });
      expect(model.data?.user?.id, 12);
      expect(model.data?.user?.centerId, 3);
      expect(model.data?.user?.cityId, 5);
    });

    test('non-map data and garbage user yield null instead of crashing', () {
      expect(LoginModel.fromJson({'status': true, 'data': []}).data, isNull);
      final model = LoginModel.fromJson({
        'status': true,
        'data': {'user': 7},
      });
      expect(model.data!.user, isNull);
    });
  });

  group('LoginRequest', () {
    test('json carries every field the API expects', () {
      expect(_request.toJson(), {
        'phone': '01000000000',
        'password': '12345678',
        'device_token': 'dev-token',
      });
    });
  });

  group('LoginCubit', () {
    test('initial state and password toggle', () async {
      final cubit = LoginCubit(FakeLoginRepo());
      expect(cubit.state, isA<LoginInitialState>());
      expect(cubit.obscurePassword, isTrue);

      cubit.togglePasswordVisibility();
      expect(cubit.obscurePassword, isFalse);
      expect(cubit.state, isA<LoginPasswordVisibilityChangedState>());
      await cubit.close();
    });

    test(
      'success emits Submitting then Success and persists token and email',
      () async {
        final repo = FakeLoginRepo(message: 'welcome');
        final cubit = LoginCubit(repo);
        final events = <LoginStates>[];
        final sub = cubit.stream.listen(events.add);

        await cubit.login(_request);
        await Future<void>.delayed(Duration.zero);

        expect(repo.calls, 1);
        expect(events.first, isA<LoginSubmittingState>());
        final success = events.last as LoginSuccessState;
        expect(success.token, 'tok-1');
        expect(success.message, 'welcome');
        expect(CacheTokenManger.userToken, 'tok-1');
        expect(CacheHelper.getData(key: StorageKeys.email), 'a@b.com');
        expect(CacheHelper.getData(key: StorageKeys.isActive), true);
        await sub.cancel();
        await cubit.close();
      },
    );

    test('isActive=false emits NotActivated with the response email', () async {
      final cubit = LoginCubit(FakeLoginRepo(isActive: false));

      await cubit.login(_request);

      final state = cubit.state as LoginNotActivatedState;
      expect(state.email, 'a@b.com');
      expect(CacheHelper.getData(key: StorageKeys.isActive), false);
      expect(CacheHelper.getData(key: StorageKeys.requiresOtp), true);
      expect(CacheTokenManger.userToken, isNull);
      await cubit.close();
    });

    test(
      'isActive=false without an email keeps the registration email',
      () async {
        await CacheHelper.saveData(key: StorageKeys.email, value: 'reg@b.com');
        final cubit = LoginCubit(FakeLoginRepo(isActive: false, email: null));

        await cubit.login(_request);

        expect((cubit.state as LoginNotActivatedState).email, 'reg@b.com');
        expect(CacheHelper.getData(key: StorageKeys.email), 'reg@b.com');
        await cubit.close();
      },
    );

    test('status false surfaces the server message', () async {
      final cubit = LoginCubit(
        FakeLoginRepo(status: false, message: 'بيانات الدخول غير صحيحة'),
      );

      await cubit.login(_request);

      expect((cubit.state as LoginErrorState).error, 'بيانات الدخول غير صحيحة');
      await cubit.close();
    });

    test('network failure surfaces the failure message', () async {
      final cubit = LoginCubit(FakeLoginRepo(shouldFail: true));

      await cubit.login(_request);

      expect((cubit.state as LoginErrorState).error, 'offline');
      await cubit.close();
    });

    test('double tap while submitting issues a single request', () async {
      final repo = FakeLoginRepo();
      final cubit = LoginCubit(repo);
      await Future.wait([cubit.login(_request), cubit.login(_request)]);
      expect(repo.calls, 1);
      await cubit.close();
    });

    test('submit without a mounted form sends nothing', () async {
      final repo = FakeLoginRepo();
      final cubit = LoginCubit(repo);
      await cubit.submit();
      expect(repo.calls, 0);
      await cubit.close();
    });

    test('resetPassword emits Submitting then Success or Error', () async {
      final repo = FakeLoginRepo();
      final cubit = LoginCubit(repo);
      final events = <LoginStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.resetPassword(email: ' a@b.com ');
      await Future<void>.delayed(Duration.zero);
      expect(events.first, isA<ResetPasswordSubmittingState>());
      expect((events.last as ResetPasswordSuccessState).message, 'sent');

      repo.resetShouldFail = true;
      await cubit.resetPassword(email: 'a@b.com');
      await Future<void>.delayed(Duration.zero);
      expect((events.last as ResetPasswordErrorState).error, 'no such email');
      expect(repo.resetCalls, 2);
      await sub.cancel();
      await cubit.close();
    });
  });

  group('LoginView', () {
    testWidgets('renders titles, CTA buttons and legal footer', (tester) async {
      _tallView(tester);
      await tester.pumpWidget(_harness(cubit: LoginCubit(FakeLoginRepo())));
      await _settle(tester);

      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('إنشاء حساب جديد'), findsOneWidget);
      expect(find.text('الدخول كزائر'), findsOneWidget);
      expect(find.text('هتبيع وتشترى بكل سهولة وسرعة وأمان'), findsOneWidget);
    });

    testWidgets('password visibility icon toggles obscuring', (tester) async {
      _tallView(tester);
      final cubit = LoginCubit(FakeLoginRepo());
      await tester.pumpWidget(_harness(cubit: cubit));
      await _settle(tester);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await _settle(tester);

      expect(cubit.obscurePassword, isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('invalid form blocks submission', (tester) async {
      _tallView(tester);
      final repo = FakeLoginRepo();
      await tester.pumpWidget(_harness(cubit: LoginCubit(repo)));
      await _settle(tester);

      await tester.tap(find.text('تسجيل الدخول'));
      await _settle(tester);

      expect(repo.calls, 0);
    });

    testWidgets('valid form signs in and opens the layout', (tester) async {
      _tallView(tester);
      final repo = FakeLoginRepo();
      final cubit = LoginCubit(repo);
      cubit.phoneController.text = '01012345678';
      cubit.passwordController.text = 'Aa1!abcd';
      await tester.pumpWidget(_harness(cubit: cubit));
      await _settle(tester);

      await tester.tap(find.text('تسجيل الدخول'));
      await _settle(tester);

      expect(repo.calls, 1);
      expect(repo.lastRequest!.phone, '01012345678');
      expect(find.text('layout-screen'), findsOneWidget);
    });

    testWidgets('an account that is not activated opens the OTP screen', (
      tester,
    ) async {
      _tallView(tester);
      final cubit = LoginCubit(FakeLoginRepo(isActive: false));
      cubit.phoneController.text = '01012345678';
      cubit.passwordController.text = 'Aa1!abcd';
      await tester.pumpWidget(_harness(cubit: cubit));
      await _settle(tester);

      await tester.tap(find.text('تسجيل الدخول'));
      await _settle(tester);

      expect(find.text('otp:a@b.com'), findsOneWidget);
    });
  });
}
