import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before
// it reaches a typed field.
/// The first non-null value among [keys]: the history endpoint has used
/// both snake_case and camelCase (and a few synonyms) over time.
dynamic _pick(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null) return value;
  }
  return null;
}

List<WalletHistoryItem> _asItems(List<dynamic> raw) => raw
    .whereType<Map>()
    .map((item) => WalletHistoryItem.fromJson(Map<String, dynamic>.from(item)))
    .toList();

/// Wallet history envelope. `data` is either the list itself or a map that
/// holds it under `history`, `transactions`, `data` or `items`.
class WalletHistoryModel {
  bool? status;
  String? message;
  List<WalletHistoryItem>? history;

  WalletHistoryModel({this.status, this.message, this.history});

  WalletHistoryModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    final raw = json['data'];
    if (raw is List) {
      history = _asItems(raw);
    } else if (raw is Map) {
      final list = _pick(Map<String, dynamic>.from(raw), const [
        'history',
        'transactions',
        'data',
        'items',
      ]);
      history = list is List ? _asItems(list) : null;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['status'] = status;
    jsonData['message'] = message;
    if (history != null) {
      jsonData['data'] = history?.map((item) => item.toJson()).toList();
    }
    return jsonData;
  }
}

/// Where a transaction is in review, normalised from the free-text
/// `status` / `status_label` the server sends (English or Arabic).
enum WalletTransactionStatus { approved, rejected, pending, unknown }

/// One wallet movement: a top-up (credit) or a payment from the wallet
/// (debit), with its review status and, for transfers, the receipt.
class WalletHistoryItem {
  int? id;
  double? amount;
  String? type;
  String? typeLabel;
  String? status;
  String? statusLabel;
  String? paymentMethod;
  String? receiptUrl;
  String? createdAt;

  WalletHistoryItem({
    this.id,
    this.amount,
    this.type,
    this.typeLabel,
    this.status,
    this.statusLabel,
    this.paymentMethod,
    this.receiptUrl,
    this.createdAt,
  });

  WalletHistoryItem.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    amount = jsonDouble(_pick(json, const ['amount', 'balance']));
    type = jsonString(json['type']);
    typeLabel = jsonString(
      _pick(json, const ['type_label', 'typeLabel', 'title']),
    );
    status = jsonString(json['status']);
    statusLabel = jsonString(
      _pick(json, const ['status_label', 'statusLabel']),
    );
    paymentMethod = jsonString(
      _pick(json, const ['payment_method', 'paymentMethod']),
    );
    receiptUrl = jsonString(
      _pick(json, const ['receipt_url', 'receiptUrl', 'receipt']),
    );
    createdAt = jsonString(
      _pick(json, const ['created_at', 'createdAt', 'date', 'created']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['amount'] = amount;
    jsonData['type'] = type;
    jsonData['type_label'] = typeLabel;
    jsonData['status'] = status;
    jsonData['status_label'] = statusLabel;
    jsonData['payment_method'] = paymentMethod;
    jsonData['receipt_url'] = receiptUrl;
    jsonData['created_at'] = createdAt;
    return jsonData;
  }
}

extension WalletHistoryItemX on WalletHistoryItem {
  static const _debitKeywords = ['debit', 'withdraw', 'pay', 'خصم', 'سحب'];

  static const _statusKeywords = {
    WalletTransactionStatus.approved: [
      'approve',
      'success',
      'accept',
      'مقبول',
      'ناجح',
      'مكتمل',
    ],
    WalletTransactionStatus.rejected: [
      'reject',
      'fail',
      'cancel',
      'مرفوض',
      'فاشل',
      'ملغي',
    ],
    WalletTransactionStatus.pending: [
      'pend',
      'review',
      'wait',
      'قيد',
      'انتظار',
      'مراجعة',
    ],
  };

  /// Money in. Anything whose `type` doesn't read as a debit counts as one.
  bool get isCredit {
    final text = (type ?? '').toLowerCase();
    return !_debitKeywords.any(text.contains);
  }

  /// [status] and [statusLabel] matched against known keywords, in the
  /// order approved, rejected, pending.
  WalletTransactionStatus get transactionStatus {
    final text = '${status ?? ''} ${statusLabel ?? ''}'.toLowerCase();
    for (final entry in _statusKeywords.entries) {
      if (entry.value.any(text.contains)) return entry.key;
    }
    return WalletTransactionStatus.unknown;
  }

  bool get hasReceipt => receiptUrl?.trim().isNotEmpty ?? false;

  /// Only the date part of [createdAt]; empty when it is missing.
  String get dateLabel {
    final text = (createdAt ?? '').trim();
    return text.length > 10 ? text.substring(0, 10) : text;
  }
}
