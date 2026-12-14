import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../lang/locale_keys.dart';
import '../extensions/log.dart';
import '../utils/log_redactor.dart';
import 'failure.dart';

/// Maps any error thrown by a repository call to a user-facing [Failure].
///
/// Non-network errors (parsing bugs, type errors) are logged and reported
/// with a localized generic message: their raw text is never shown to users.
Failure handleError(Object error) {
  if (error is Failure) return error;
  if (error is DioException) return ServerFailure.fromDioError(error);
  logError('Unexpected repository error: ${redact(error.toString())}');
  return ServerFailure(LocaleKeys.errorUnexpected.tr());
}
