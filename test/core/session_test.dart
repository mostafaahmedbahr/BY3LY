import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/app_services/local_services/session_manager.dart';
import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/core/routing/session_watcher.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_states.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/core_test_harness.dart';

/// Answers every request with [status]/[body] and records what was sent.
class _FakeAdapter implements HttpClientAdapter {
  int status = 200;
  Object body = const {'status': true};
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    await requestStream?.drain<void>();
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, String> secure;

  setUp(() async {
    secure = installSecureStorageMock();
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    CacheTokenManger.userToken = null;
    addTearDown(() => CacheTokenManger.userToken = null);
  });

  group('CacheHelper', () {
    test('stores plain values in SharedPreferences', () async {
      await CacheHelper.saveData(key: 'n', value: 3);
      await CacheHelper.saveData(key: 'list', value: ['a', 'b']);
      expect(CacheHelper.getData(key: 'n'), 3);
      expect(CacheHelper.getData(key: 'list'), ['a', 'b']);
    });

    test('routes sensitive keys to secure storage', () async {
      await CacheHelper.saveData(key: StorageKeys.userEmail, value: 'a@b.c');
      expect(CacheHelper.getData(key: StorageKeys.userEmail), 'a@b.c');
      expect(secure[StorageKeys.userEmail], 'a@b.c');
      expect(CacheHelper.sharedPreferences.get(StorageKeys.userEmail), isNull);
    });

    test('rejects types SharedPreferences cannot store', () {
      expect(
        () => CacheHelper.saveData(key: 'map', value: {'a': 1}),
        throwsArgumentError,
      );
    });

    test('clearUserData wipes session data but keeps preferences', () async {
      await CacheHelper.saveData(key: StorageKeys.otp, value: '1234');
      await CacheHelper.saveData(key: StorageKeys.userPhone, value: '010');
      await CacheHelper.saveData(key: StorageKeys.language, value: 'en');

      await CacheHelper.clearUserData();

      expect(CacheHelper.getData(key: StorageKeys.otp), isNull);
      expect(CacheHelper.getData(key: StorageKeys.userPhone), isNull);
      expect(secure, isNot(contains(StorageKeys.userPhone)));
      expect(CacheHelper.getData(key: StorageKeys.language), 'en');
    });
  });

  group('AuthCubit', () {
    test('emits each session state once, skipping repeats', () async {
      final cubit = AuthCubit();
      addTearDown(cubit.close);
      final states = <AuthState>[];
      final sub = cubit.stream.listen(states.add);
      addTearDown(sub.cancel);

      await SessionManager.logout();
      await SessionManager.logout();
      cubit
        ..loginAsGuest()
        ..loginAsGuest()
        ..loginWithToken('t')
        ..checkAuthStatus();
      await pumpEventQueue();

      expect(states, [
        isA<AuthLoggedOutState>(),
        isA<AuthGuestState>(),
        isA<AuthLoggedInState>(),
        isA<AuthLoggedOutState>(),
      ]);
    });

    test('guest mode is persisted and restored', () async {
      AuthCubit().loginAsGuest();
      await pumpEventQueue();
      final restored = AuthCubit()..checkAuthStatus();
      expect(restored.state, isA<AuthGuestState>());
      expect(restored.isGuest, isTrue);
    });

    test('follows SessionManager.logout', () async {
      final cubit = AuthCubit()..loginAsGuest();
      addTearDown(cubit.close);
      final wipe = SessionManager.logout();
      expect(cubit.state, isA<AuthLoggedOutState>());
      expect(cubit.isGuest, isFalse);
      await wipe;
    });
  });

  group('SessionManager.logout', () {
    test('clears memory at once and storage when awaited', () async {
      await CacheTokenManger.saveUserToken('secret');
      await CacheHelper.saveData(key: StorageKeys.email, value: 'a@b.c');
      await CacheHelper.saveData(key: StorageKeys.isGuest, value: true);
      await CacheHelper.saveData(key: StorageKeys.language, value: 'en');

      final done = SessionManager.logout();
      // Synchronous readers already see a logged-out user.
      expect(CacheTokenManger.userToken, isNull);
      expect(CacheHelper.getData(key: StorageKeys.email), isNull);
      expect(CacheHelper.getData(key: StorageKeys.isGuest), isNull);

      await done;
      expect(secure, isEmpty);
      expect(CacheHelper.getData(key: StorageKeys.language), 'en');
    });

    test('parallel calls share one wipe', () async {
      final a = SessionManager.logout();
      final b = SessionManager.logout();
      expect(identical(a, b), isTrue);
      await a;
    });
  });

  group('ApiService', () {
    late _FakeAdapter adapter;
    late Dio dio;
    late ApiService api;

    setUp(() {
      adapter = _FakeAdapter();
      dio = Dio()..httpClientAdapter = adapter;
      api = ApiService(dio);
      if (!getIt.isRegistered<AppRouter>()) {
        getIt.registerSingleton<AppRouter>(AppRouter());
      }
    });

    test('sends JSON, language and bearer headers', () async {
      await CacheHelper.saveData(key: StorageKeys.language, value: 'en');
      CacheTokenManger.userToken = 'tok';

      await api.getData(endPoint: '/home');

      final headers = adapter.requests.single.headers;
      expect(headers['Content-Type'], 'application/json');
      expect(headers['Accept-Language'], 'en');
      expect(headers['Authorization'], 'Bearer tok');
    });

    test('defaults to Arabic and omits Authorization for guests', () async {
      await api.getData(endPoint: '/home');
      final headers = adapter.requests.single.headers;
      expect(headers['Accept-Language'], 'ar');
      expect(headers.containsKey('Authorization'), isFalse);
    });

    test('multipart uploads keep their boundary and never leak the '
        'multipart header into later requests', () async {
      await api.postData(
        endPoint: '/upload',
        data: FormData.fromMap({'name': 'x'}),
        isMultipart: true,
      );
      await api.postData(endPoint: '/json', data: '{}');

      expect(
        adapter.requests.first.headers['content-type'] ??
            adapter.requests.first.headers['Content-Type'],
        startsWith('multipart/form-data; boundary='),
      );
      expect(adapter.requests.last.headers['Content-Type'], 'application/json');
      expect(dio.options.headers['Content-Type'], isNull);
    });

    test('errors reach repositories already mapped to a ServerFailure', () {
      adapter
        ..status = 400
        ..body = {'message': 'Invalid phone'};
      expect(
        api.getData(endPoint: '/x'),
        throwsA(
          isA<DioException>().having(
            (e) => (e.error as ServerFailure?)?.errMessage,
            'failure message',
            'Invalid phone',
          ),
        ),
      );
    });

    test('a 401 without a session does not log anyone out', () async {
      await CacheHelper.saveData(key: StorageKeys.userPhone, value: '010');
      adapter.status = 401;

      await expectLater(
        api.postData(endPoint: '/login', data: '{}'),
        throwsA(isA<DioException>()),
      );
      await pumpEventQueue();

      expect(CacheHelper.getData(key: StorageKeys.userPhone), '010');
    });

    test('a 401 without a session sends no unauthorized event', () async {
      var events = 0;
      final sub = api.onUnauthorized.listen((_) => events++);
      addTearDown(sub.cancel);
      adapter.status = 401;

      await expectLater(
        api.postData(endPoint: '/login', data: '{}'),
        throwsA(isA<DioException>()),
      );
      await pumpEventQueue();

      expect(events, 0);
    });

    test('a 401 on an authenticated request ends the session once', () async {
      await CacheTokenManger.saveUserToken('revoked');
      await CacheHelper.saveData(key: StorageKeys.userPhone, value: '010');
      adapter.status = 401;
      var events = 0;
      var wipedBeforeEvent = false;
      final sub = api.onUnauthorized.listen((_) {
        events++;
        wipedBeforeEvent = secure.isEmpty;
      });
      addTearDown(sub.cancel);

      final calls = [api.getData(endPoint: '/a'), api.getData(endPoint: '/b')];
      for (final call in calls) {
        await expectLater(call, throwsA(isA<DioException>()));
      }
      await pumpEventQueue();

      // One event for the burst, sent once storage is wiped.
      expect(events, 1);
      expect(wipedBeforeEvent, isTrue);
      expect(CacheTokenManger.userToken, isNull);
      expect(secure, isEmpty);
      expect(CacheHelper.getData(key: StorageKeys.userPhone), isNull);
    });
  });

  group('SessionWatcher', () {
    setUp(() {
      if (!getIt.isRegistered<ApiService>()) {
        getIt.registerSingleton<ApiService>(ApiService(Dio()));
      }
      SessionWatcher.start();
      addTearDown(() {
        SessionWatcher.stop();
        LayoutCubit.pageIndex = 0;
      });
    });

    test('any logout sends the bottom navigation back home at once', () async {
      LayoutCubit.pageIndex = 3;

      final done = SessionManager.logout();
      expect(LayoutCubit.pageIndex, 0);
      await done;
    });
  });
}
