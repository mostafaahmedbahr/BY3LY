import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer skeleton bubbles shown on the first load — more premium than a
/// bare spinner.
class SupportChatLoading extends StatelessWidget {
  const SupportChatLoading({super.key});

  /// (width factor, aligned to the end) for each skeleton bubble.
  static const _rows = [
    (0.56, false),
    (0.42, true),
    (0.7, false),
    (0.35, true),
    (0.48, false),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE7ECE8),
      highlightColor: isDark
          ? const Color(0xFF2C3A50)
          : const Color(0xFFFAFBFA),
      period: const Duration(milliseconds: 1500),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
        itemCount: _rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final (widthFactor, alignEnd) = _rows[index];
          return _SkeletonRow(widthFactor: widthFactor, alignEnd: alignEnd);
        },
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.widthFactor, required this.alignEnd});

  final double widthFactor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final alignment = alignEnd
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    return Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        alignment: alignment,
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
