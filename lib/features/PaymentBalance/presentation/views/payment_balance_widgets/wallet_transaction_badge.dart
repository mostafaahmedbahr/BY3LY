import 'package:flutter/material.dart';

/// The gradient arrow chip at the start of a history card.
class WalletTransactionBadge extends StatelessWidget {
  const WalletTransactionBadge({
    super.key,
    required this.color,
    required this.pointsUp,
  });

  final Color color;
  final bool pointsUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.55)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        pointsUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
        color: Colors.white,
        size: 22,
      ),
    );
  }
}
