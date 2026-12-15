import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

import '../models/notifications_model.dart';

abstract class NotificationsRepo {
  /// The endpoint requires a `type` filter; the app only shows the
  /// `general` bucket and filters by read status on the client.
  static const String defaultType = 'general';

  Future<Either<Failure, NotificationsModel>> getNotifications({
    int page = 1,
    int perPage = 15,
    String type = defaultType,
  });

  /// The write calls succeed with [unit]; a `status: false` answer from the
  /// server is reported as a [Failure] so callers can roll back.
  Future<Either<Failure, Unit>> markAsRead(String notificationId);

  Future<Either<Failure, Unit>> markAllAsRead();

  Future<Either<Failure, Unit>> delete(String notificationId);

  Future<Either<Failure, Unit>> deleteAll();
}
