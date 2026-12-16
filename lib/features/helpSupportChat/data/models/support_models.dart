import 'package:by3ly/core/general_models/json_value.dart';

// Models for the support chat API. The backend may send the same field as
// `int`, `double`, `String` or `null` depending on the endpoint, so every
// value is normalised before it reaches a strongly typed field.

class SupportMessageModel {
  const SupportMessageModel({
    this.id,
    this.conversationId,
    this.senderId,
    this.senderRole,
    this.isMine,
    this.isFromSupport,
    this.type,
    this.body,
    this.image,
    this.isRead,
    this.readAt,
    this.isDeleted,
    this.createdAt,
  });

  factory SupportMessageModel.fromJson(Map<String, dynamic> json) =>
      SupportMessageModel(
        id: jsonInt(json['id']),
        conversationId: jsonInt(json['conversation_id']),
        senderId: jsonInt(json['sender_id']),
        senderRole: json['sender_role']?.toString(),
        isMine: jsonBool(json['is_mine']),
        isFromSupport: jsonBool(json['is_from_support']),
        type: json['type']?.toString(),
        body: json['body']?.toString(),
        image: json['image']?.toString(),
        isRead: jsonBool(json['is_read']),
        readAt: json['read_at']?.toString(),
        isDeleted: jsonBool(json['is_deleted']),
        createdAt: json['created_at']?.toString(),
      );

  final int? id;
  final int? conversationId;
  final int? senderId;
  final String? senderRole;
  final bool? isMine;
  final bool? isFromSupport;
  final String? type;
  final String? body;
  final String? image;
  final bool? isRead;
  final String? readAt;
  final bool? isDeleted;
  final String? createdAt;

  bool get isImage => type == 'image' && (image?.isNotEmpty ?? false);

  bool get fromSupport =>
      isFromSupport == true ||
      (senderRole != null && senderRole!.toLowerCase() != 'user');

  /// Sent by the current user (anything not from staff counts as mine).
  bool get sentByMe => isMine == true || !fromSupport;

  bool get hasBody => body?.trim().isNotEmpty ?? false;

  DateTime? get createdAtDate =>
      createdAt == null ? null : DateTime.tryParse(createdAt!)?.toLocal();

  Map<String, dynamic> toJson() => {
    'id': id,
    'conversation_id': conversationId,
    'sender_id': senderId,
    'sender_role': senderRole,
    'is_mine': isMine,
    'is_from_support': isFromSupport,
    'type': type,
    'body': body,
    'image': image,
    'is_read': isRead,
    'read_at': readAt,
    'is_deleted': isDeleted,
    'created_at': createdAt,
  };

  SupportMessageModel copyWith({
    String? body,
    String? image,
    bool? isRead,
    String? readAt,
    bool? isDeleted,
  }) {
    return SupportMessageModel(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      senderRole: senderRole,
      isMine: isMine,
      isFromSupport: isFromSupport,
      type: type,
      body: body ?? this.body,
      image: image ?? this.image,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
    );
  }
}

class SupportPagination {
  const SupportPagination({
    this.total,
    this.perPage,
    this.currentPage,
    this.totalPages,
    this.lastPage,
  });

  factory SupportPagination.fromJson(Map<String, dynamic> json) {
    final totalPages =
        jsonInt(json['total_pages']) ?? jsonInt(json['last_page']);
    return SupportPagination(
      total: jsonInt(json['total']),
      perPage: jsonInt(json['per_page']),
      currentPage: jsonInt(json['current_page']),
      totalPages: totalPages,
      lastPage: jsonInt(json['last_page']) ?? totalPages,
    );
  }

  final int? total;
  final int? perPage;
  final int? currentPage;
  final int? totalPages;
  final int? lastPage;

  Map<String, dynamic> toJson() => {
    'total': total,
    'per_page': perPage,
    'current_page': currentPage,
    'total_pages': totalPages,
    'last_page': lastPage,
  };
}

class SupportConversationResponse {
  const SupportConversationResponse({
    this.status,
    this.message,
    this.conversationId,
  });

  factory SupportConversationResponse.fromJson(Map<String, dynamic> json) {
    // The thread payload differs per release; look for the id in every
    // shape the backend is known to produce.
    final data = jsonMap(json['data']);
    final conversation = jsonMap(data?['conversation']) ?? data;
    return SupportConversationResponse(
      status: jsonBool(json['status']),
      message: json['message']?.toString(),
      conversationId: jsonInt(
        conversation?['id'] ?? data?['conversation_id'] ?? data?['id'],
      ),
    );
  }

  final bool? status;
  final String? message;
  final int? conversationId;
}

class SupportMessagesResponse {
  const SupportMessagesResponse({
    this.status,
    this.message,
    this.messages,
    this.pagination,
  });

  factory SupportMessagesResponse.fromJson(Map<String, dynamic> json) {
    final data = jsonMap(json['data']);
    return SupportMessagesResponse(
      status: jsonBool(json['status']),
      message: json['message']?.toString(),
      messages: switch (data?['messages']) {
        final List list =>
          list
              .whereType<Map<String, dynamic>>()
              .map(SupportMessageModel.fromJson)
              .toList(),
        _ => null,
      },
      pagination: switch (jsonMap(data?['pagination'])) {
        final Map<String, dynamic> p => SupportPagination.fromJson(p),
        _ => null,
      },
    );
  }

  final bool? status;
  final String? message;
  final List<SupportMessageModel>? messages;
  final SupportPagination? pagination;
}

class SendSupportMessageResponse {
  const SendSupportMessageResponse({
    this.status,
    this.message,
    this.supportMessage,
  });

  factory SendSupportMessageResponse.fromJson(Map<String, dynamic> json) {
    final data = jsonMap(json['data']);
    // `data.message` holds the created message object; some releases send
    // it at the top level instead.
    final messageMap = jsonMap(data?['message']) ?? jsonMap(json['message']);
    final topMessage = json['message'];
    return SendSupportMessageResponse(
      status: jsonBool(json['status']),
      // Top-level `message` may be the created-message object; only keep it
      // as text when it actually is text.
      message: messageMap != null
          ? (topMessage is String ? topMessage : null)
          : topMessage?.toString(),
      supportMessage: messageMap == null
          ? null
          : SupportMessageModel.fromJson(messageMap),
    );
  }

  final bool? status;
  final String? message;
  final SupportMessageModel? supportMessage;
}

/// Envelope carrying an `unread_count`, either inside `data` or at the top
/// level. Shared by the unread-count and mark-read endpoints.
abstract class _UnreadCountEnvelope {
  const _UnreadCountEnvelope({this.status, this.message, this.unreadCount});

  final bool? status;
  final String? message;
  final int? unreadCount;

  static int? parseCount(Map<String, dynamic> json) =>
      jsonInt(jsonMap(json['data'])?['unread_count']) ??
      jsonInt(json['unread_count']);
}

class SupportUnreadResponse extends _UnreadCountEnvelope {
  const SupportUnreadResponse({super.status, super.message, super.unreadCount});

  factory SupportUnreadResponse.fromJson(Map<String, dynamic> json) =>
      SupportUnreadResponse(
        status: jsonBool(json['status']),
        message: json['message']?.toString(),
        unreadCount: _UnreadCountEnvelope.parseCount(json),
      );
}

class SupportReadResponse extends _UnreadCountEnvelope {
  const SupportReadResponse({super.status, super.message, super.unreadCount});

  factory SupportReadResponse.fromJson(Map<String, dynamic> json) =>
      SupportReadResponse(
        status: jsonBool(json['status']),
        message: json['message']?.toString(),
        unreadCount: _UnreadCountEnvelope.parseCount(json),
      );
}
