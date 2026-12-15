import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/features/otp/data/models/otp_model.dart';
import 'package:by3ly/features/otp/data/models/resend_otp_model.dart';
import 'package:by3ly/features/otp/data/models/verify_otp_request.dart';
import 'package:by3ly/features/otp/data/repos/otp_repo.dart';
import 'package:by3ly/features/otp/presentation/view_model/otp_cubit.dart';
import 'package:by3ly/features/otp/presentation/view_model/otp_states.dart';
import 'package:by3ly/features/otp/presentation/views/otp_view.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeOtpRepo implements OtpRepo {
  FakeOtpRepo({
    this.verifyStatus = true,
    this.resendStatus = true,
    this.shouldFail = false,
  });

  final bool verifyStatus;
  final bool resendStatus;
  final bool shouldFail;

  int verifyCalls = 0;
  int resendCalls = 0;
  VerifyOtpRequest? lastRequest;
  String? lastResendEmail;

  @override
  Future<Either<Failure, OtpModel>> verifyOtp(VerifyOtpRequest request) async {
    verifyCalls++;
    lastRequest = request;
    if (shouldFail) return Left(ServerFailure('offline'));
    return Right(
      OtpModel.fromJson({
        'status': verifyStatus,
        'message': verifyStatus ? 'تم التفعيل' : 'كود غير صحيح',
        'data': {
          'user': {'id': 7, 'name': 'Ahmed', 'token': 'tok-7'},
          'isActive': true,
        },
      }),
    );
  }

  @override
  Future<Either<Failure, ResendOtpModel>> resendOtp({
    required String email,
  }) async {
    resendCalls++;
    lastResendEmail = email;
    if (shouldFail) return Left(ServerFailure('offline'));
    return Right(
      ResendOtpModel.fromJson({
        'status': resendStatus,
        'message': resendStatus ? 'تم إعادة الإرسال' : 'فشل',
        'data': {'phone': '01000000000', 'code': 123456},
      }),
    );
  }
}

const _request = VerifyOtpRequest(
  email: 'a@b.com',
  otp: '123456',
  deviceToken: 'dev',
);

Widget _harness({required OtpCubit cubit}) {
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
              BlocProvider<OtpCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              theme: theme,
              routes: {
                Routes.chooseLocationView: (_) => const Scaffold(
                  body: Center(child: Text('choose-location-screen')),
                ),
              },
              home: const OtpView(),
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

  group('OtpModel parsing', () {
    test('full envelope with user + token parses', () {
      final model = OtpModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'user': {'id': '7', 'name': 'Ahmed', 'token': 'tok-7'},
          'isActive': true,
        },
      });
      expect(model.status, isTrue);
      expect(model.data?.user?.token, 'tok-7');
      expect(model.data?.resolvedToken, 'tok-7');
      expect(model.data?.user?.id, 7);
    });

    test('status variants 1/"1"/0 all parse', () {
      expect(OtpModel.fromJson({'status': 1}).status, isTrue);
      expect(OtpModel.fromJson({'status': '1'}).status, isTrue);
      expect(OtpModel.fromJson({'status': 0}).status, isFalse);
    });

    test('non-map data envelope produces null', () {
      expect(OtpModel.fromJson({'status': true, 'data': []}).data, isNull);
    });

    test('data-level token wins and a "null" token counts as none', () {
      final dataLevel = OtpModel.fromJson({
        'data': {
          'access_token': 'tok-data',
          'user': {'token': 'tok-user'},
        },
      });
      expect(dataLevel.data?.resolvedToken, 'tok-data');

      final nullToken = OtpModel.fromJson({
        'data': {
          'token': 'null',
          'user': {'token': ''},
        },
      });
      expect(nullToken.data?.resolvedToken, isNull);
    });
  });

  group('ResendOtpModel parsing', () {
    test('code arriving as int and as string parses', () {
      final a = ResendOtpModel.fromJson({
        'status': true,
        'data': {'phone': 'x', 'code': 123456},
      });
      final b = ResendOtpModel.fromJson({
        'status': true,
        'data': {'phone': 'x', 'code': '123457'},
      });
      expect(a.data?.code, 123456);
      expect(b.data?.code, 123457);
    });
  });

  group('VerifyOtpRequest', () {
    test('json carries every field the API expects', () {
      expect(_request.toJson(), {
        'email': 'a@b.com',
        'otp': '123456',
        'device_token': 'dev',
      });
    });
  });

  group('OtpCubit', () {
    test('starts in the initial state with the resend cooldown running', () {
      final cubit = OtpCubit(FakeOtpRepo(), email: 'a@b.com');
      expect(cubit.state, isA<OtpInitialState>());
      expect(cubit.resendCountdown.value, OtpCubit.resendCooldownSeconds);
      expect(cubit.canResend, isFalse);
      cubit.close();
    });

    test('email falls back to the saved one', () async {
      await CacheHelper.saveData(key: StorageKeys.email, value: 'reg@b.com');
      final cubit = OtpCubit(FakeOtpRepo());
      expect(cubit.email, 'reg@b.com');
      await cubit.close();
    });

    test('verify success stores token and email, emits success', () async {
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo);
      final events = <OtpStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.verifyOtp(_request);
      await Future<void>.delayed(Duration.zero);

      expect(repo.verifyCalls, 1);
      expect(events.first, isA<VerifyOtpSubmittingState>());
      final success = events.last as VerifyOtpSuccessState;
      expect(success.token, 'tok-7');
      expect(success.message, 'تم التفعيل');
      expect(CacheTokenManger.userToken, 'tok-7');
      expect(CacheHelper.getData(key: StorageKeys.email), 'a@b.com');
      expect(CacheHelper.getData(key: StorageKeys.isGuest), false);
      await sub.cancel();
      await cubit.close();
    });

    test('verify status false surfaces the server message', () async {
      final cubit = OtpCubit(FakeOtpRepo(verifyStatus: false));
      await cubit.verifyOtp(_request);
      expect((cubit.state as VerifyOtpErrorState).error, 'كود غير صحيح');
      expect(CacheTokenManger.userToken, isNull);
      await cubit.close();
    });

    test('verify network failure surfaces the failure message', () async {
      final cubit = OtpCubit(FakeOtpRepo(shouldFail: true));
      await cubit.verifyOtp(_request);
      expect((cubit.state as VerifyOtpErrorState).error, 'offline');
      await cubit.close();
    });

    test('double tap while verifying issues a single request', () async {
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo);
      await Future.wait([cubit.verifyOtp(_request), cubit.verifyOtp(_request)]);
      expect(repo.verifyCalls, 1);
      await cubit.close();
    });

    test('submit sends nothing until the code is complete', () async {
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo, email: 'a@b.com');

      cubit.pinController.text = '123';
      await cubit.submit();
      expect(repo.verifyCalls, 0);

      cubit.pinController.text = '123456';
      await cubit.submit();
      expect(repo.verifyCalls, 1);
      expect(repo.lastRequest!.email, 'a@b.com');
      expect(repo.lastRequest!.otp, '123456');
      await cubit.close();
    });

    test('resend is ignored during the cooldown', () async {
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo, email: 'a@b.com');
      await cubit.resendOtp();
      expect(repo.resendCalls, 0);
      await cubit.close();
    });

    test('resend success emits the message with the code', () async {
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo, email: 'a@b.com');
      cubit.resendCountdown.value = 0;

      await cubit.resendOtp();

      expect(repo.resendCalls, 1);
      expect(repo.lastResendEmail, 'a@b.com');
      expect(
        (cubit.state as ResendOtpSuccessState).message,
        'تم إعادة الإرسال 123456',
      );
      expect(cubit.resendCountdown.value, OtpCubit.resendCooldownSeconds);
      await cubit.close();
    });

    test('resend failure surfaces the server message', () async {
      final cubit = OtpCubit(FakeOtpRepo(resendStatus: false));
      cubit.resendCountdown.value = 0;

      await cubit.resendOtp();

      expect((cubit.state as ResendOtpErrorState).error, 'فشل');
      await cubit.close();
    });
  });

  group('OtpView', () {
    testWidgets('shows the email and counts down to the resend button', (
      tester,
    ) async {
      _tallView(tester);
      final cubit = OtpCubit(FakeOtpRepo(), email: 'a@b.com');
      await tester.pumpWidget(_harness(cubit: cubit));
      await _settle(tester);

      expect(find.text('a@b.com'), findsOneWidget);
      expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
      expect(find.byIcon(Icons.refresh_rounded), findsNothing);

      await tester.pump(const Duration(seconds: 61));
      await tester.pump();
      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);

      await cubit.close();
    });

    testWidgets('a complete code verifies and opens choose location', (
      tester,
    ) async {
      _tallView(tester);
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo, email: 'a@b.com');
      cubit.pinController.text = '123456';
      await tester.pumpWidget(_harness(cubit: cubit));
      await _settle(tester);

      await tester.tap(find.text('تأكيد'));
      await _settle(tester);

      expect(repo.verifyCalls, 1);
      expect(find.text('choose-location-screen'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('an incomplete code is not sent', (tester) async {
      _tallView(tester);
      final repo = FakeOtpRepo();
      final cubit = OtpCubit(repo, email: 'a@b.com');
      await tester.pumpWidget(_harness(cubit: cubit));
      await _settle(tester);

      await tester.tap(find.text('تأكيد'));
      await _settle(tester);

      expect(repo.verifyCalls, 0);
      await cubit.close();
    });
  });
}
