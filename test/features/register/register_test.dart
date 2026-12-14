import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/features/register/data/models/register_model.dart';
import 'package:by3ly/features/register/data/models/register_request.dart';
import 'package:by3ly/features/register/data/repos/register_repo.dart';
import 'package:by3ly/features/register/presentation/view_model/birth_date.dart';
import 'package:by3ly/features/register/presentation/view_model/register_cubit.dart';
import 'package:by3ly/features/register/presentation/view_model/register_states.dart';
import 'package:by3ly/features/register/presentation/views/register_view.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final Map<String, dynamic> _successJson = {
  'status': true,
  'message': 'تم إنشاء الحساب',
  'data': {
    'requires_otp': true,
    'otp': '5678',
    'email': 'resolved@mail.com',
    'next_step': 'otp',
    'expires_in': '600',
    'user': {
      'id': '55',
      'name': 'أحمد محمود',
      'email': 'ahmed@mail.com',
      'phone': '01012345678',
      'created_at': '2026-01-01',
    },
  },
};

class FakeRegisterRepo implements RegisterRepo {
  int calls = 0;
  bool shouldFail = false;
  RegisterRequest? lastRequest;

  @override
  Future<Either<Failure, RegisterModel>> register(
    RegisterRequest request,
  ) async {
    calls++;
    lastRequest = request;
    if (shouldFail) return Left(ServerFailure('fetch failed'));
    return Right(
      RegisterModel.fromJson(Map<String, dynamic>.from(_successJson)),
    );
  }
}

const _request = RegisterRequest(
  phone: '01012345678',
  name: 'أحمد محمود',
  email: 'ahmed@mail.com',
  password: 'Aa1!abcd',
  age: 28,
);

Widget _harness({
  required Widget child,
  List<BlocProvider> providers = const [],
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
          builder: (context) => MultiBlocProvider(
            providers: [...providers],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              theme: theme,
              routes: {
                Routes.otpView: (_) =>
                    const Scaffold(body: Center(child: Text('otp-screen'))),
              },
              home: Scaffold(body: child),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    // RegisterCubit persists the email via FlutterSecureStorage; widget tests
    // need a channel stub or the awaited platform call never returns.
    const secureChannel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureChannel, (call) async => null);
  });

  group('RegisterModel parsing', () {
    test('parses the full envelope with scalar coercion', () {
      final model = RegisterModel.fromJson(_successJson);
      expect(model.status, isTrue);
      expect(model.message, 'تم إنشاء الحساب');

      final data = model.data!;
      expect(data.requiresOtp, isTrue);
      expect(data.otp, '5678');
      expect(data.expiresIn, 600);
      expect(data.nextStep, 'otp');
      expect(data.user!.id, 55);
      expect(model.data!.resolvedEmail, 'resolved@mail.com');
      expect(model.data!.activationCode, '5678');
    });

    test('tolerates non-map data and garbage user', () {
      final model = RegisterModel.fromJson({
        'status': '1',
        'data': {'user': 7, 'requires_otp': '1'},
      });
      expect(model.status, isTrue);
      expect(model.data!.user, isNull);
      expect(model.data!.requiresOtp, isTrue);

      final model2 = RegisterModel.fromJson({'status': true, 'data': 'nope'});
      expect(model2.data, isNull);
    });

    test('resolvedEmail falls back to the nested user email', () {
      final model = RegisterModel.fromJson({
        'status': true,
        'data': {
          'user': {'email': 'nested@mail.com'},
        },
      });
      expect(model.data!.resolvedEmail, 'nested@mail.com');
    });

    test('activationCode prefers otp over legacy code', () {
      final model = RegisterModel.fromJson({
        'status': true,
        'data': {'otp': '1111', 'code': '2222'},
      });
      expect(model.data!.activationCode, '1111');

      final legacy = RegisterModel.fromJson({
        'status': true,
        'data': {'code': '2222'},
      });
      expect(legacy.data!.activationCode, '2222');
    });
  });

  group('birth date helpers', () {
    test('ageOn counts full years only', () {
      final born = DateTime(2000, 6, 15);
      expect(ageOn(born, DateTime(2026, 6, 14)), 25);
      expect(ageOn(born, DateTime(2026, 6, 15)), 26);
      expect(ageOn(born, DateTime(2026, 12, 1)), 26);
    });

    test('latestAllowedBirthDate is exactly minRegisterAge years ago', () {
      final today = DateTime(2026, 3, 9);
      final latest = latestAllowedBirthDate(today);
      expect(latest, DateTime(2026 - minRegisterAge, 3, 9));
      expect(ageOn(latest, today), minRegisterAge);
    });

    test('formatBirthDate pads day and month', () {
      expect(formatBirthDate(DateTime(1999, 2, 3)), '03/02/1999');
    });
  });

  group('RegisterRequest', () {
    test('form data carries every field the API expects', () async {
      final form = await _request.toFormData();
      final fields = Map.fromEntries(form.fields);
      expect(fields['phone'], '01012345678');
      expect(fields['email'], 'ahmed@mail.com');
      expect(fields['age'], '28');
      expect(fields['center_id'], '1');
      expect(fields['city_id'], '1');
      expect(fields['registration_source'], 'app');
      expect(form.files, isEmpty);
    });
  });

  group('RegisterCubit', () {
    test('initial state and password toggles', () async {
      final cubit = RegisterCubit(FakeRegisterRepo());
      expect(cubit.state, isA<RegisterInitialState>());
      expect(cubit.obscurePassword, isTrue);
      expect(cubit.obscureConfirmPassword, isTrue);

      final events = <RegisterStates>[];
      final sub = cubit.stream.listen(events.add);
      cubit.togglePasswordVisibility();
      cubit.toggleConfirmPasswordVisibility();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.obscurePassword, isFalse);
      expect(cubit.obscureConfirmPassword, isFalse);
      expect(
        events,
        everyElement(isA<RegisterPasswordVisibilityChangedState>()),
      );
      expect(events, hasLength(2));
      await sub.cancel();
      await cubit.close();
    });

    test('setBirthDate stores the date, the label and the age', () async {
      final cubit = RegisterCubit(FakeRegisterRepo());
      final born = DateTime(DateTime.now().year - 30, 1, 1);
      cubit.setBirthDate(born, label: 'label');
      expect(cubit.birthDate, born);
      expect(cubit.birthDateController.text, 'label');
      expect(cubit.age, 30);
      expect(cubit.state, isA<RegisterBirthDateChangedState>());
      await cubit.close();
    });

    test('register success emits Submitting then Success, caches the email '
        'and clears the form', () async {
      final repo = FakeRegisterRepo();
      final cubit = RegisterCubit(repo);
      cubit.nameController.text = 'x';
      cubit.setBirthDate(DateTime(1990), label: 'x');
      final events = <RegisterStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.register(_request);
      await Future<void>.delayed(Duration.zero);

      expect(repo.calls, 1);
      expect(events.first, isA<RegisterSubmittingState>());
      final success = events.last as RegisterSuccessState;
      expect(success.email, 'resolved@mail.com');
      expect(success.otp, '5678');
      expect(success.message, 'تم إنشاء الحساب');
      expect(CacheHelper.getData(key: StorageKeys.email), 'resolved@mail.com');
      expect(
        CacheHelper.getData(key: StorageKeys.pendingFreeAdsWelcome),
        'resolved@mail.com',
      );
      expect(cubit.nameController.text, isEmpty);
      expect(cubit.birthDate, isNull);
      expect(cubit.birthDateController.text, isEmpty);
      await sub.cancel();
      await cubit.close();
    });

    test('register failure emits Submitting then Error', () async {
      final repo = FakeRegisterRepo()..shouldFail = true;
      final cubit = RegisterCubit(repo);
      final events = <RegisterStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.register(_request);
      await Future<void>.delayed(Duration.zero);

      expect(events.first, isA<RegisterSubmittingState>());
      expect((events.last as RegisterErrorState).error, 'fetch failed');
      await sub.cancel();
      await cubit.close();
    });

    test(
      'register with status false emits Error with the server message',
      () async {
        final cubit = RegisterCubit(_StatusFalseRepo());
        final events = <RegisterStates>[];
        final sub = cubit.stream.listen(events.add);

        await cubit.register(_request);
        await Future<void>.delayed(Duration.zero);

        expect((events.last as RegisterErrorState).error, 'البريد مستخدم');
        await sub.cancel();
        await cubit.close();
      },
    );

    test('submit without a mounted form sends nothing', () async {
      final repo = FakeRegisterRepo();
      final cubit = RegisterCubit(repo);
      await cubit.submit();
      expect(repo.calls, 0);
      await cubit.close();
    });
  });

  group('Register widgets', () {
    Future<RegisterCubit> seededCubit() async =>
        RegisterCubit(FakeRegisterRepo());

    testWidgets('screen renders header title and CTA', (tester) async {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = await seededCubit();
      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<RegisterCubit>.value(value: cubit)],
          child: const RegisterView(),
        ),
      );
      await _settle(tester);

      expect(find.text('إنشاء حساب جديد'), findsOneWidget);
      expect(find.text('التسجيل'), findsOneWidget);
      expect(find.text('اكتب رقم الهاتف هنا'), findsOneWidget);
    });

    testWidgets('password visibility icon toggles obscuring', (tester) async {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cubit = await seededCubit();
      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<RegisterCubit>.value(value: cubit)],
          child: const RegisterView(),
        ),
      );
      await _settle(tester);

      expect(cubit.obscurePassword, isTrue);
      await tester.tap(find.byIcon(Icons.visibility_off).first);
      await _settle(tester);
      expect(cubit.obscurePassword, isFalse);
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('invalid form blocks submission', (tester) async {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = FakeRegisterRepo();
      final cubit = RegisterCubit(repo);
      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<RegisterCubit>.value(value: cubit)],
          child: const RegisterView(),
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('التسجيل'));
      await _settle(tester);

      expect(repo.calls, 0);
    });

    testWidgets('valid form registers and navigates to OTP', (tester) async {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = FakeRegisterRepo();
      final cubit = RegisterCubit(repo);
      cubit.phoneController.text = '01012345678';
      cubit.nameController.text = 'أحمد محمود';
      cubit.emailController.text = 'ahmed@mail.com';
      cubit.passwordController.text = 'Aa1!abcd';
      cubit.confirmPasswordController.text = 'Aa1!abcd';
      final born = DateTime(DateTime.now().year - 28, 1, 1);
      cubit.setBirthDate(born, label: '01/01/${born.year}');

      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<RegisterCubit>.value(value: cubit)],
          child: const RegisterView(),
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('التسجيل'));
      await _settle(tester);

      expect(repo.calls, 1);
      expect(repo.lastRequest!.age, 28);
      expect(repo.lastRequest!.phone, '01012345678');
      expect(find.text('otp-screen'), findsOneWidget);
      expect(CacheHelper.getData(key: StorageKeys.email), 'resolved@mail.com');
      // Fields are cleared after a successful registration.
      expect(cubit.phoneController.text, isEmpty);
    });
  });
}

/// Repo stub: the server responds with `{status: false, message: ...}`.
class _StatusFalseRepo implements RegisterRepo {
  @override
  Future<Either<Failure, RegisterModel>> register(
    RegisterRequest request,
  ) async {
    return Right(
      RegisterModel.fromJson({'status': false, 'message': 'البريد مستخدم'}),
    );
  }
}
