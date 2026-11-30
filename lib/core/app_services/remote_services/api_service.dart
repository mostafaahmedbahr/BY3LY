import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../../features/layout/presentation/view_model/layout_cubit.dart';
import '../../errors/failure.dart';
import '../../security/pin_rotation_manager.dart';
import '../../extensions/log.dart';
import '../../routing/app_router.dart';
import '../../routing/routes.dart';
import '../../utils/app_consts/storage_keys.dart';
import '../local_services/cache_helper.dart';
import '../local_services/cache_token.dart';
import 'end_points.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio) {
    _dio.options.baseUrl = EndPoints.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    // Attach interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add default headers
          options.headers["Accept"] = "application/json";
          options.headers["Content-Type"] = "application/json";

          // Send current language so server returns data in the selected language.
          final savedLang = CacheHelper.getData(key: StorageKeys.language);
          final langCode = (savedLang is String && savedLang.isNotEmpty)
              ? savedLang
              : 'ar';
          options.headers["Accept-Language"] = langCode;
          options.headers["lang"] = langCode;

          // Add user token if available
          if (CacheTokenManger.userToken != null &&
              CacheTokenManger.userToken!.isNotEmpty) {
            options.headers["Authorization"] =
                "Bearer ${CacheTokenManger.userToken}";
          }

          logWarning('➡️ [REQUEST] ${options.method} ${options.uri}');
          logWarning('Headers: ${options.headers}');
          logWarning('Data: ${options.data}');
          logWarning('Query: ${options.queryParameters}');

          return handler.next(options); // continue
        },
        onResponse: (response, handler) {
          logSuccess(
            '✅ [RESPONSE] [${response.statusCode}] ${response.requestOptions.uri}',
          );
          logSuccess('Response Data: ${response.data}');
          return handler.next(response); // continue
        },
        onError: (DioException error, handler) async {
          logError('❌ [ERROR] ${error.message}');
          logError('Request: ${error.requestOptions.uri}');
          // Example: handle token expiration (401 Unauthorized)
          final failure = ServerFailure.fromDioError(error);
          logError('❌ [ERROR] ${failure.errMessage}');
          if (error.response?.statusCode == 401) {
            // for some reasons the token can be invalidated before it is expired by the backend.
            // then we should navigate the user back to login page
            _performLogout();
          }
          return handler.reject(error.copyWith(error: failure));
        },
      ),
    );

    // كل شيء يظهر كاملًا في Debug فقط — ولا شيء في Release.
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
      );
    }
  }

  /// Refreshes the trusted certificate anchors from the API host.
  ///
  /// Called once after startup (fire-and-forget). Failures are swallowed by
  /// [PinRotationManager] so offline/404 responses never affect the app.
  Future<bool> refreshCertificatePins() {
    if (!getIt.isRegistered<PinRotationManager>()) return Future.value(false);
    return getIt<PinRotationManager>().refresh(_dio);
  }

  Future<void> _performLogout() async {
    CacheTokenManger.userToken = null;
    CacheTokenManger.clearUserToken();
    const storage = FlutterSecureStorage();
    await storage.deleteAll();
    await CacheHelper.clearUserData();
    LayoutCubit.pageIndex = 0;

    // Show error toast and navigate to login
    if (getIt<AppRouter>().navigatorKey.currentContext != null) {
      Toast.showErrorToast(
        msg: LocaleKeys.youLoggedOutPleaseLoginAgain.tr(),
        context: getIt<AppRouter>().navigatorKey.currentContext!,
      );
      getIt<AppRouter>().navigatorKey.currentState?.pushNamedAndRemoveUntil(
        Routes.loginView,
        (route) => false,
      );
    }
  }

  // Now no need to manually add headers everywhere
  Future<Response> postData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
    bool isMultipart = false,
    Map<String, String>? headers,
  }) async {
    if (isMultipart) {
      _dio.options.headers["Content-Type"] = "multipart/form-data";
    }
    return await _dio.post(
      endPoint,
      data: data,
      queryParameters: query,
      options: Options(headers: headers),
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
