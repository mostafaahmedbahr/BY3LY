import 'package:flutter/material.dart';

import '../../../data/models/wallet_history_model.dart';
import 'wallet_formatters.dart';

/// The review status of a history item as a colored pill. Renders nothing
/// when there is no status at all.
class WalletStatusPill extends StatelessWidget {
  const WalletStatusPill({super.key, required this.item});

  final WalletHistoryItem item;

  String _text(BuildContext context, WalletTransactionStatus status) {
    final localized = status.label(context);
    if (localized != null) return localized;
    final label = item.statusLabel?.trim() ?? '';
    return label.isNotEmpty ? label : (item.status ?? '').trim();
  }

  @override
  Widget build(BuildContext context) {
    final status = item.transactionStatus;
    final text = _text(context, status);
    if (text.isEmpty) return const SizedBox.shrink();
    final color = status.color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
