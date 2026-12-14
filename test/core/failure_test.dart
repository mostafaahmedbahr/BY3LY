import 'dart:io';

import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

// Without a loaded EasyLocalization, `tr()` returns the key itself, so these
// tests assert on locale keys: proof that every message is localizable.

DioException _dioError(
  DioExceptionType type, {
  Object? error,
  int? status,
  Object? body,
}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    error: error,
    response: status == null
        ? null
        : Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('ServerFailure.fromDioError', () {
    final cases = <DioExceptionType, String>{
      DioExceptionType.connectionTimeout: LocaleKeys.errorConnectionTimeout,
      DioExceptionType.sendTimeout: LocaleKeys.errorSendTimeout,
      DioExceptionType.receiveTimeout: LocaleKeys.errorReceiveTimeout,
      DioExceptionType.badCertificate: LocaleKeys.errorBadCertificate,
      DioExceptionType.cancel: LocaleKeys.errorRequestCancelled,
      DioExceptionType.connectionError: LocaleKeys.errorNoInternet,
      DioExceptionType.unknown: LocaleKeys.errorUnexpected,
    };
    cases.forEach((type, key) {
      test('$type maps to the localized "$key" message', () {
        expect(ServerFailure.fromDioError(_dioError(type)).errMessage, key);
      });
    });

    test('an unknown error caused by a socket failure means no internet', () {
      final failure = ServerFailure.fromDioError(
        _dioError(
          DioExceptionType.unknown,
          error: const SocketException('Failed host lookup'),
        ),
      );
      expect(failure.errMessage, LocaleKeys.errorNoInternet);
    });

    test('an error already mapped by the interceptor is returned as is', () {
      final mapped = ServerFailure('from server', fieldErrors: {'a': 1});
      final failure = ServerFailure.fromDioError(
        _dioError(DioExceptionType.unknown, error: mapped),
      );
      expect(identical(failure, mapped), isTrue);
    });

    test('bad responses are parsed from the body', () {
      final failure = ServerFailure.fromDioError(
        _dioError(
          DioExceptionType.badResponse,
          status: 400,
          body: {'message': 'Invalid phone'},
        ),
      );
      expect(failure.errMessage, 'Invalid phone');
    });
  });

  group('ServerFailure.fromResponse', () {
    test('422 returns the first field error and keeps all field errors', () {
      final errors = {
        'phone': ['Phone already taken'],
        'email': ['Email invalid'],
      };
      final failure = ServerFailure.fromResponse(422, {'data': errors});
      expect(failure.errMessage, 'Phone already taken');
      expect(failure.fieldErrors, errors);
    });

    test('422 accepts a plain string field error', () {
      final failure = ServerFailure.fromResponse(422, {
        'data': {'receipt': 'Receipt required'},
      });
      expect(failure.errMessage, 'Receipt required');
    });

    test('404 with field errors uses the first one, without fieldErrors', () {
      final failure = ServerFailure.fromResponse(404, {
        'data': {
          'id': ['Not found'],
        },
      });
      expect(failure.errMessage, 'Not found');
      expect(failure.fieldErrors, isNull);
    });

    test('422 with empty field errors falls back to the generic message', () {
      final failure = ServerFailure.fromResponse(422, {
        'data': <String, dynamic>{},
      });
      expect(failure.errMessage, LocaleKeys.errorUnexpected);
    });

    test('uses the envelope message for other status codes', () {
      expect(
        ServerFailure.fromResponse(500, {'message': 'Server down'}).errMessage,
        'Server down',
      );
    });

    test('blank or missing messages fall back to the generic message', () {
      expect(
        ServerFailure.fromResponse(500, {'message': '  '}).errMessage,
        LocaleKeys.errorUnexpected,
      );
      expect(
        ServerFailure.fromResponse(500, <String, dynamic>{}).errMessage,
        LocaleKeys.errorUnexpected,
      );
      expect(
        ServerFailure.fromResponse(500, null).errMessage,
        LocaleKeys.errorUnexpected,
      );
      expect(
        ServerFailure.fromResponse(500, [1, 2]).errMessage,
        LocaleKeys.errorUnexpected,
      );
    });

    test('a plain-text body is shown as is', () {
      expect(
        ServerFailure.fromResponse(503, 'Maintenance').errMessage,
        'Maintenance',
      );
    });
  });

  group('handleError', () {
    test('maps Dio errors through ServerFailure.fromDioError', () {
      expect(
        handleError(_dioError(DioExceptionType.connectionError)).errMessage,
        LocaleKeys.errorNoInternet,
      );
    });

    test('returns existing failures unchanged', () {
      final failure = ServerFailure('kept');
      expect(identical(handleError(failure), failure), isTrue);
    });

    test('never shows raw exception text to the user', () {
      final failure = handleError(
        const FormatException('Unexpected character at offset 3'),
      );
      expect(failure.errMessage, LocaleKeys.errorUnexpected);
      expect(failure.errMessage, isNot(contains('FormatException')));
    });
  });
}
