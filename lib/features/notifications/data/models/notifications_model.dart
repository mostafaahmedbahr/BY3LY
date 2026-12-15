import 'package:by3ly/core/general_models/json_value.dart';

/// Response envelope of `GET /api/notifications`.
class NotificationsModel {
  const NotificationsModel({this.status, this.message, this.data});

  factory NotificationsModel.fromJson(Map<String, dynamic> json) {
    final data = jsonMap(json['data']);
    return NotificationsModel(
      status: jsonBool(json['status']),
      message: jsonString(json['message']),
      data: data == null ? null : NotificationsPage.fromJson(data),
    );
  }

  final bool? status;
  final String? message;
  final NotificationsPage? data;
}

/// One page of notifications plus the account-wide unread count.
class NotificationsPage {
  const NotificationsPage({
    this.notifications = const [],
    this.pagination,
    this.unreadCount,
  });

  factory NotificationsPage.fromJson(Map<String, dynamic> json) {
    final pagination = jsonMap(json['pagination']);
    return NotificationsPage(
      // Malformed entries are skipped: one bad item must never take the
      // whole response down.
      notifications:
          jsonList(json['notifications'], AppNotification.fromJson) ?? const [],
      pagination: pagination == null ? null : Pagination.fromJson(pagination),
      unreadCount: jsonInt(json['unread_count']),
    );
  }

  final List<AppNotification> notifications;
  final Pagination? pagination;

  /// Server-side unread total across every page, not just this one.
  final int? unreadCount;
}

class Pagination {
  const Pagination({this.currentPage, this.lastPage, this.perPage, this.total});

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    currentPage: jsonInt(json['current_page']),
    lastPage: jsonInt(json['last_page']),
    perPage: jsonInt(json['per_page']),
    total: jsonInt(json['total']),
  );

  final int? currentPage;
  final int? lastPage;
  final int? perPage;
  final int? total;
}

/// A single in-app notification.
///
/// Named `AppNotification` so it doesn't clash with Flutter's own
/// `Notification` class from the widgets library.
class AppNotification {
  const AppNotification({
    this.id,
    this.type,
    this.title,
    this.body,
    this.payload,
    this.isRead = false,
    this.readAt,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: jsonString(json['id']),
        type: jsonString(json['type']),
        title: jsonString(json['title']),
        body: jsonString(json['body']),
        // A Map, a List or null depending on the notification type.
        payload: json['data'],
        // Some responses omit `is_read` and only send `read_at`.
        isRead: jsonBool(json['is_read']) ?? json['read_at'] != null,
        readAt: jsonString(json['read_at']),
        createdAt: jsonString(json['created_at']),
      );

  final String? id;
  final String? type;
  final String? title;
  final String? body;
  final Object? payload;
  final bool isRead;
  final String? readAt;
  final String? createdAt;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    payload: payload,
    isRead: isRead ?? this.isRead,
    readAt: readAt,
    createdAt: createdAt,
  );
}
