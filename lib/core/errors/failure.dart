import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../lang/locale_keys.dart';

abstract class Failure {
  final String errMessage;
  Failure(this.errMessage);
}

/// A failed API call. [errMessage] is always user-facing: either the
/// server's own message or a localized fallback.
class ServerFailure extends Failure {
  ServerFailure(super.errMessage, {this.fieldErrors});

  /// Validation errors of a 422 response, keyed by field name
  /// (e.g. payment_method / receipt / transfer_reference).
  final Map<String, dynamic>? fieldErrors;

  factory ServerFailure.fromDioError(DioException dioException) {
    // ApiService's interceptor already mapped this error; don't map it twice
    // (the second pass would lose the original socket error).
    final Object? mapped = dioException.error;
    if (mapped is ServerFailure) return mapped;

    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
        return ServerFailure(LocaleKeys.errorConnectionTimeout.tr());
      case DioExceptionType.sendTimeout:
        return ServerFailure(LocaleKeys.errorSendTimeout.tr());
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ServerFailure(LocaleKeys.errorReceiveTimeout.tr());
      case DioExceptionType.badCertificate:
        return ServerFailure(LocaleKeys.errorBadCertificate.tr());
      case DioExceptionType.badResponse:
        return ServerFailure.fromResponse(
          dioException.response?.statusCode ?? 0,
          dioException.response?.data,
        );
      case DioExceptionType.cancel:
        return ServerFailure(LocaleKeys.errorRequestCancelled.tr());
      case DioExceptionType.connectionError:
        return ServerFailure(LocaleKeys.errorNoInternet.tr());
      case DioExceptionType.unknown:
        if (mapped.toString().contains('SocketException')) {
          return ServerFailure(LocaleKeys.errorNoInternet.tr());
        }
        return ServerFailure(LocaleKeys.errorUnexpected.tr());
    }
  }

  factory ServerFailure.fromResponse(int statusCode, dynamic response) {
    final String fallback = LocaleKeys.errorUnexpected.tr();

    if (response is String && response.trim().isNotEmpty) {
      return ServerFailure(response);
    }
    if (response is! Map<String, dynamic>) return ServerFailure(fallback);

    // Laravel validation (422) and "not found" (404) responses carry the
    // per-field errors in `data`; the first one is the most relevant.
    final dynamic errors = response['data'];
    if ((statusCode == 422 || statusCode == 404) &&
        errors is Map<String, dynamic>) {
      return ServerFailure(
        _firstFieldError(errors) ?? fallback,
        fieldErrors: statusCode == 422 ? errors : null,
      );
    }

    final String? message = response['message']?.toString();
    return ServerFailure(
      (message == null || message.trim().isEmpty) ? fallback : message,
    );
  }

  static String? _firstFieldError(Map<String, dynamic> errors) {
    if (errors.isEmpty) return null;
    final dynamic first = errors.values.first;
    if (first is List && first.isNotEmpty) return first.first.toString();
    if (first is String && first.isNotEmpty) return first;
    return null;
  }
}
