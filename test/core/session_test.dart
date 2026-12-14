import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'package:by3ly/core/shared_cubits/auth_cubit/auth_states.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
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

      cubit
        ..logout()
        ..logout()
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

    test('logout clears the token', () async {
      await CacheTokenManger.saveUserToken('secret');
      AuthCubit().logout();
      await pumpEventQueue();
      expect(CacheTokenManger.userToken, isNull);
      expect(secure, isNot(contains(CacheTokenManger.storageKey)));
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

    test('a 401 on an authenticated request ends the session once', () async {
      await CacheTokenManger.saveUserToken('revoked');
      await CacheHelper.saveData(key: StorageKeys.userPhone, value: '010');
      adapter.status = 401;

      final calls = [api.getData(endPoint: '/a'), api.getData(endPoint: '/b')];
      for (final call in calls) {
        await expectLater(call, throwsA(isA<DioException>()));
      }
      await pumpEventQueue();

      expect(CacheTokenManger.userToken, isNull);
      expect(secure, isEmpty);
      expect(CacheHelper.getData(key: StorageKeys.userPhone), isNull);
    });
  });
}
