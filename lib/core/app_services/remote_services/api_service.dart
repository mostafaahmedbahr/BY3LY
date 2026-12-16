import 'dart:async';

import 'package:dio/dio.dart';

import '../../errors/failure.dart';
import '../../extensions/log.dart';
import '../../security/pin_rotation_manager.dart';
import '../../utils/app_consts/storage_keys.dart';
import '../../utils/log_redactor.dart';
import '../local_services/cache_helper.dart';
import '../local_services/cache_token.dart';
import '../local_services/session_manager.dart';
import 'end_points.dart';
import 'service_locator.dart';

class ApiService {
  final Dio _dio;

  final StreamController<void> _unauthorized =
      StreamController<void>.broadcast();

  /// Fires after the backend rejected the session's token (401) and the
  /// session was ended and wiped. The network layer knows nothing about
  /// screens: the UI listens to this to tell the user and open the login.
  Stream<void> get onUnauthorized => _unauthorized.stream;

  ApiService(this._dio) {
    _dio.options.baseUrl = EndPoints.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers["Accept"] = "application/json";
          // Dio sets the multipart content type (with its boundary) itself.
          if (options.data is! FormData) {
            options.headers["Content-Type"] = "application/json";
          }

          // Send current language so server returns data in the selected language.
          final savedLang = CacheHelper.getData(key: StorageKeys.language);
          final langCode = (savedLang is String && savedLang.isNotEmpty)
              ? savedLang
              : 'ar';
          options.headers["Accept-Language"] = langCode;
          options.headers["lang"] = langCode;

          final token = CacheTokenManger.userToken;
          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          // Never log the raw URI/headers/body: they carry bearer tokens,
          // passwords, OTPs and signed URLs. Log metadata only.
          logWarning(
            '➡️ [REQUEST] ${options.method} ${safeEndpoint(options.uri)}',
          );
          logWarning('Headers: ${redact(options.headers)}');
          logWarning('Data: ${redact(options.data)}');
          logWarning('Query: ${redact(options.queryParameters)}');

          return handler.next(options);
        },
        onResponse: (response, handler) {
          logSuccess(
            '✅ [RESPONSE] [${response.statusCode}] '
            '${safeEndpoint(response.requestOptions.uri)}',
          );
          // Response bodies contain tokens and PII; intentionally omitted.
          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          logError('❌ [ERROR] ${redact(error.message)}');
          logError(
            'Request: ${error.requestOptions.method} '
            '${safeEndpoint(error.requestOptions.uri)}',
          );
          final failure = ServerFailure.fromDioError(error);
          logError('❌ [ERROR] ${redact(failure.errMessage)}');
          // The backend can revoke a token before it expires: end the
          // session. Requests sent without a token (guests, the login form)
          // also get 401s and must not log anyone out, and 401s from
          // requests already in flight find the token gone.
          final sentToken = error.requestOptions.headers.containsKey(
            "Authorization",
          );
          final hasSession = CacheTokenManger.userToken?.isNotEmpty ?? false;
          if (error.response?.statusCode == 401 && sentToken && hasSession) {
            unawaited(_endRevokedSession());
          }
          return handler.reject(error.copyWith(error: failure));
        },
      ),
    );

    // No PrettyDioLogger: it printed bearer tokens, passwords and PII. The
    // interceptor above logs redacted metadata only.
  }

  /// Refreshes the trusted certificate anchors from the API host.
  ///
  /// Called once after startup (fire-and-forget). Failures are swallowed by
  /// [PinRotationManager] so offline/404 responses never affect the app.
  Future<bool> refreshCertificatePins() {
    if (!getIt.isRegistered<PinRotationManager>()) return Future.value(false);
    return getIt<PinRotationManager>().refresh(_dio);
  }

  /// [SessionManager.logout] drops the token synchronously, so the other
  /// 401s of a parallel burst find no session and never get here: the event
  /// fires once per revoked session. [SessionManager.logout] never throws.
  Future<void> _endRevokedSession() async {
    await SessionManager.logout();
    _unauthorized.add(null);
  }

  /// [isMultipart] is only a hint: Dio always sends [FormData] as
  /// multipart with the right boundary.
  Future<Response> postData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
    bool isMultipart = false,
    Map<String, String>? headers,
  }) async {
    return await _dio.post(
      endPoint,
      data: data,
      queryParameters: query,
      options: Options(
        headers: headers,
        contentType: isMultipart ? Headers.multipartFormDataContentType : null,
      ),
    );
  }

  Future<Response> getData({
    required String endPoint,
    Map<String, dynamic>? query,
  }) async {
    return await _dio.get(endPoint, queryParameters: query);
  }

  Future<Response> putData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
  }) async {
    return await _dio.put(endPoint, data: data, queryParameters: query);
  }

  Future<Response> patchData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
  }) async {
    return await _dio.patch(endPoint, data: data, queryParameters: query);
  }

  Future<Response> deleteData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
  }) async {
    return await _dio.delete(endPoint, data: data, queryParameters: query);
  }
}
