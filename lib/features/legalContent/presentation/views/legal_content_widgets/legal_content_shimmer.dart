import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';

/// Shimmer placeholders shaped like the page card and its footer.
class LegalContentShimmer extends StatelessWidget {
  const LegalContentShimmer({super.key});

  static const _heights = [44.0, 110.0, 110.0, 44.0];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        for (var i = 0; i < _heights.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          SimmerLoading(height: _heights[i], raduis: i == 0 ? 10 : 16),
        ],
      ],
    );
  }
}
