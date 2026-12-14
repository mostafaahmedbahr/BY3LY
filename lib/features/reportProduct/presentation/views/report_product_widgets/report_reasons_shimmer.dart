import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';

/// Placeholder rows while the reasons load.
class ReportReasonsShimmer extends StatelessWidget {
  const ReportReasonsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: SimmerLoading(height: 50, raduis: 14),
        ),
      ),
    );
  }
}
