import 'package:by3ly/core/general_models/json_value.dart';
import '../../../../core/app_services/remote_services/end_points.dart';

num? _toNum(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  return num.tryParse(value.toString().replaceAll(',', '').trim());
}

T? _parse<T>(dynamic value, T Function(Map<String, dynamic> json) fromJson) {
  final map = jsonMap(value);
  return map == null ? null : fromJson(map);
}

/// Resolves a possibly-relative image path returned by the API.
String resolveChatImageUrl(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
  const base = EndPoints.baseUrl;
  final cleanBase = base.endsWith('/') ? base : '$base/';
  final cleanRaw = raw.startsWith('/') ? raw.substring(1) : raw;
  return '$cleanBase$cleanRaw';
}

/// Groups a number with thousands separators: `4500000` -> `4,500,000`.
String formatChatPrice(num? value) {
  if (value == null) return '';
  final isWhole = value == value.roundToDouble();
  final text = isWhole ? value.toInt().toString() : value.toString();
  final parts = text.split('.');
  final digits = parts.first.replaceAll('-', '');
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final prefix = text.startsWith('-') ? '-' : '';
  return parts.length > 1 ? '$prefix$buffer.${parts.last}' : '$prefix$buffer';
}

class ChatUserModel {
  int? id;
  String? name;
  String? image;

  ChatUserModel({this.id, this.name, this.image});

  ChatUserModel.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    image = jsonString(json['image']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    return data;
  }
}

class ChatProductModel {
  int? id;
  String? name;
  num? price;
  String? image;

  ChatProductModel({this.id, this.name, this.price, this.image});

  ChatProductModel.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    price = _toNum(json['price']);
    image = jsonString(json['image']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['image'] = image;
    return data;
  }

  String get priceLabel => formatChatPrice(price);
}

class ChatMessageModel {
  int? id;
  int? conversationId;
  int? senderId;
  bool? isMine;
  String? type;
  String? body;
  String? image;
  bool? isRead;
  String? readAt;
  bool? isDeleted;
  String? createdAt;

  ChatMessageModel({
    this.id,
    this.conversationId,
    this.senderId,
    this.isMine,
    this.type,
    this.body,
    this.image,
    this.isRead,
    this.readAt,
    this.isDeleted,
    this.createdAt,
  });

  ChatMessageModel.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    conversationId = jsonInt(json['conversation_id']);
    senderId = jsonInt(json['sender_id']);
    isMine = jsonBool(json['is_mine']);
    type = jsonString(json['type']);
    body = jsonString(json['body']);
    image = jsonString(json['image']);
    isRead = jsonBool(json['is_read']);
    readAt = jsonString(json['read_at']);
    isDeleted = jsonBool(json['is_deleted']);
    createdAt = jsonString(json['created_at']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['conversation_id'] = conversationId;
    data['sender_id'] = senderId;
    data['is_mine'] = isMine;
    data['type'] = type;
    data['body'] = body;
    data['image'] = image;
    data['is_read'] = isRead;
    data['read_at'] = readAt;
    data['is_deleted'] = isDeleted;
    data['created_at'] = createdAt;
    return data;
  }

  bool get isImage => type == 'image' && (image?.isNotEmpty ?? false);

  /// Absolute URL of [image], safe to hand to an image widget.
  String get imageUrl => resolveChatImageUrl(image);

  DateTime? get createdAtDate =>
      createdAt == null ? null : DateTime.tryParse(createdAt!)?.toLocal();

  /// The local tombstone used when the delete endpoint returns no message.
  /// [copyWith] cannot clear fields (it ignores `null`), so build it here.
  ChatMessageModel asDeleted() => ChatMessageModel(
    id: id,
    conversationId: conversationId,
    senderId: senderId,
    isMine: isMine,
    type: type,
    isRead: isRead,
    readAt: readAt,
    isDeleted: true,
    createdAt: createdAt,
  );

  ChatMessageModel copyWith({
    String? body,
    String? image,
    bool? isRead,
    String? readAt,
    bool? isDeleted,
  }) {
    return ChatMessageModel(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      isMine: isMine,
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

class ConversationModel {
  int? id;
  bool? isSeller;
  ChatUserModel? otherUser;
  ChatProductModel? product;
  ChatMessageModel? lastMessage;
  int? unreadCount;
  String? updatedAt;

  ConversationModel({
    this.id,
    this.isSeller,
    this.otherUser,
    this.product,
    this.lastMessage,
    this.unreadCount,
    this.updatedAt,
  });

  ConversationModel.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    isSeller = jsonBool(json['is_seller']);
    otherUser = _parse(json['other_user'], ChatUserModel.fromJson);
    product = _parse(json['product'], ChatProductModel.fromJson);
    lastMessage = _parse(json['last_message'], ChatMessageModel.fromJson);
    unreadCount = jsonInt(json['unread_count']) ?? 0;
    updatedAt = jsonString(json['updated_at']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['is_seller'] = isSeller;
    if (otherUser != null) data['other_user'] = otherUser!.toJson();
    if (product != null) data['product'] = product!.toJson();
    if (lastMessage != null) data['last_message'] = lastMessage!.toJson();
    data['unread_count'] = unreadCount;
    data['updated_at'] = updatedAt;
    return data;
  }

  ConversationModel copyWith({
    ChatMessageModel? lastMessage,
    int? unreadCount,
    String? updatedAt,
  }) {
    return ConversationModel(
      id: id,
      isSeller: isSeller,
      otherUser: otherUser,
      product: product,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ChatPagination {
  int? total;
  int? perPage;
  int? currentPage;
  int? totalPages;
  int? lastPage;

  ChatPagination({
    this.total,
    this.perPage,
    this.currentPage,
    this.totalPages,
    this.lastPage,
  });

  ChatPagination.fromJson(Map<String, dynamic> json) {
    total = jsonInt(json['total']);
    perPage = jsonInt(json['per_page']);
    currentPage = jsonInt(json['current_page']);
    totalPages = jsonInt(json['total_pages']) ?? jsonInt(json['last_page']);
    lastPage = jsonInt(json['last_page']) ?? totalPages;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['total'] = total;
    data['per_page'] = perPage;
    data['current_page'] = currentPage;
    data['total_pages'] = totalPages;
    data['last_page'] = lastPage;
    return data;
  }
}

class ConversationsResponse {
  bool? status;
  String? message;
  ConversationsData? data;

  ConversationsResponse({this.status, this.message, this.data});

  ConversationsResponse.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    data = _parse(json['data'], ConversationsData.fromJson);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) data['data'] = this.data!.toJson();
    return data;
  }
}

class ConversationsData {
  List<ConversationModel>? conversations;
  ChatPagination? pagination;
  int? unreadCount;

  ConversationsData({this.conversations, this.pagination, this.unreadCount});

  ConversationsData.fromJson(Map<String, dynamic> json) {
    conversations = jsonList(json['conversations'], ConversationModel.fromJson);
    pagination = _parse(json['pagination'], ChatPagination.fromJson);
    unreadCount = jsonInt(json['unread_count']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (conversations != null) {
      data['conversations'] = conversations!.map((e) => e.toJson()).toList();
    }
    if (pagination != null) data['pagination'] = pagination!.toJson();
    data['unread_count'] = unreadCount;
    return data;
  }
}

class ChatMessagesResponse {
  bool? status;
  String? message;
  ChatMessagesData? data;

  ChatMessagesResponse({this.status, this.message, this.data});

  ChatMessagesResponse.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    data = _parse(json['data'], ChatMessagesData.fromJson);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) data['data'] = this.data!.toJson();
    return data;
  }
}

class ChatMessagesData {
  List<ChatMessageModel>? messages;
  ChatPagination? pagination;

  ChatMessagesData({this.messages, this.pagination});

  ChatMessagesData.fromJson(Map<String, dynamic> json) {
    messages = jsonList(json['messages'], ChatMessageModel.fromJson);
    pagination = _parse(json['pagination'], ChatPagination.fromJson);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (messages != null) {
      data['messages'] = messages!.map((e) => e.toJson()).toList();
    }
    if (pagination != null) data['pagination'] = pagination!.toJson();
    return data;
  }
}

class ChatUnreadResponse {
  bool? status;
  String? message;
  int? unreadCount;

  ChatUnreadResponse({this.status, this.message, this.unreadCount});

  ChatUnreadResponse.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    unreadCount = jsonInt(jsonMap(json['data'])?['unread_count']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    data['data'] = {'unread_count': unreadCount};
    return data;
  }
}

class CreateConversationResponse {
  bool? status;
  String? message;
  ConversationModel? conversation;

  CreateConversationResponse({this.status, this.message, this.conversation});

  CreateConversationResponse.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    conversation = _parse(
      jsonMap(json['data'])?['conversation'],
      ConversationModel.fromJson,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (conversation != null) {
      data['data'] = {'conversation': conversation!.toJson()};
    }
    return data;
  }
}

class SendMessageResponse {
  bool? status;
  String? message;
  ChatMessageModel? chatMessage;

  SendMessageResponse({this.status, this.message, this.chatMessage});

  SendMessageResponse.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    chatMessage = _parse(
      jsonMap(json['data'])?['message'],
      ChatMessageModel.fromJson,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (chatMessage != null) {
      data['data'] = {'message': chatMessage!.toJson()};
    }
    return data;
  }
}

class DeletedMessageResponse {
  bool? status;
  String? message;
  ChatMessageModel? chatMessage;

  DeletedMessageResponse({this.status, this.message, this.chatMessage});

  DeletedMessageResponse.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    chatMessage = _parse(
      jsonMap(json['data'])?['message'],
      ChatMessageModel.fromJson,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (chatMessage != null) {
      data['data'] = {'message': chatMessage!.toJson()};
    }
    return data;
  }
}
