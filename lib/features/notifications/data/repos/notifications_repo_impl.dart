import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../models/notifications_model.dart';
import 'notifications_repo.dart';

class NotificationsRepoImpl implements NotificationsRepo {
  NotificationsRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, NotificationsModel>> getNotifications({
    int page = 1,
    int perPage = 15,
    String type = NotificationsRepo.defaultType,
  }) async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.notifications,
        query: {'type': type, 'page': page, 'per_page': perPage},
      );
      final result = NotificationsModel.fromJson(response.data);
      logWarning(
        'NotificationsRepoImpl page $page: '
        '${result.data?.notifications.length ?? 0} items, '
        'unread=${result.data?.unreadCount}',
      );
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAsRead(String notificationId) => _write(
    'markAsRead',
    () => _apiService.patchData(
      endPoint: EndPoints.notificationRead(notificationId),
    ),
  );

  @override
  Future<Either<Failure, Unit>> markAllAsRead() => _write(
    'markAllAsRead',
    () => _apiService.patchData(endPoint: EndPoints.notificationsReadAll),
  );

  @override
  Future<Either<Failure, Unit>> delete(String notificationId) => _write(
    'delete',
    () => _apiService.deleteData(
      endPoint: EndPoints.notificationById(notificationId),
    ),
  );

  @override
  Future<Either<Failure, Unit>> deleteAll() => _write(
    'deleteAll',
    () => _apiService.deleteData(endPoint: EndPoints.notifications),
  );

  /// Runs a write call and maps its envelope to success or [Failure].
  Future<Either<Failure, Unit>> _write(
    String action,
    Future<Response> Function() request,
  ) async {
    try {
      final response = await request();
      final body = response.data;
      if (body is Map) {
        final result = GeneralModel.fromJson(Map<String, dynamic>.from(body));
        if (result.status == false) {
          logWarning(
            'NotificationsRepoImpl $action rejected: ${result.message}',
          );
          return left(ServerFailure(result.message ?? ''));
        }
      }
      return right(unit);
    } catch (e) {
      logWarning('NotificationsRepoImpl $action error: $e');
      return left(handleError(e));
    }
  }
}
