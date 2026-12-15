import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../models/support_models.dart';
import 'support_chat_repository.dart';

class SupportChatRepositoryImpl implements SupportChatRepository {
  SupportChatRepositoryImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, SupportConversationResponse>> getConversation() {
    return _guard(() async {
      final response = await _apiService.getData(
        endPoint: EndPoints.supportConversation,
      );
      return SupportConversationResponse.fromJson(_mapOf(response.data));
    });
  }

  @override
  Future<Either<Failure, SupportUnreadResponse>> getUnreadCount() {
    return _guard(() async {
      final response = await _apiService.getData(
        endPoint: EndPoints.supportUnreadCount,
      );
      return SupportUnreadResponse.fromJson(_mapOf(response.data));
    });
  }

  @override
  Future<Either<Failure, SupportMessagesResponse>> getMessages({
    int? beforeId,
    int? afterId,
    int page = 1,
    int perPage = 30,
  }) {
    return _guard(() async {
      final response = await _apiService.getData(
        endPoint: EndPoints.supportMessages,
        query: {
          'page': page,
          'per_page': perPage,
          'before_id': ?beforeId,
          'after_id': ?afterId,
        },
      );
      return SupportMessagesResponse.fromJson(_mapOf(response.data));
    });
  }

  @override
  Future<Either<Failure, SendSupportMessageResponse>> sendTextMessage({
    required String body,
  }) {
    return _guard(() async {
      final response = await _apiService.postData(
        endPoint: EndPoints.supportMessages,
        data: {'body': body},
      );
      return SendSupportMessageResponse.fromJson(_mapOf(response.data));
    });
  }

  @override
  Future<Either<Failure, SendSupportMessageResponse>> sendImageMessage({
    required String imagePath,
    String? body,
  }) {
    return _guard(() async {
      final caption = body?.trim() ?? '';
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split(RegExp(r'[\\/]')).last,
        ),
        if (caption.isNotEmpty) 'body': caption,
      });
      final response = await _apiService.postData(
        endPoint: EndPoints.supportMessages,
        data: formData,
        isMultipart: true,
      );
      return SendSupportMessageResponse.fromJson(_mapOf(response.data));
    });
  }

  @override
  Future<Either<Failure, SupportReadResponse>> markRead() {
    return _guard(() async {
      final response = await _apiService.patchData(
        endPoint: EndPoints.supportRead,
      );
      return SupportReadResponse.fromJson(_mapOf(response.data));
    });
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() body) async {
    try {
      return right(await body());
    } catch (e) {
      // The support endpoints return validation errors at the top level
      // (`{status, number, message, errors}`) instead of inside `data`, so
      // read them before falling back to the global mapper.
      final validationMessage = e is DioException
          ? _validationMessage(e)
          : null;
      if (validationMessage != null) {
        return left(ServerFailure(validationMessage));
      }
      return left(handleError(e));
    }
  }

  String? _validationMessage(DioException exception) {
    if (exception.response?.statusCode != 422) return null;
    final data = exception.response?.data;
    if (data is! Map) return null;

    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      if (firstError != null) return firstError.toString();
    }
    return data['message']?.toString();
  }
}

Map<String, dynamic> _mapOf(Object? data) => switch (data) {
  Map<String, dynamic>() => data,
  Map() => Map<String, dynamic>.from(data),
  _ => const {},
};
