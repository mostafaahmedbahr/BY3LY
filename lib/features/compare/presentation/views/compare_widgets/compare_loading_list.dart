import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';

/// Shimmer rows shown while the first comparison loads.
class CompareLoadingList extends StatelessWidget {
  const CompareLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      itemCount: 6,
      itemBuilder: (context, _) => const SimmerLoading(height: 56, raduis: 14),
      separatorBuilder: (context, _) => const SizedBox(height: 12),
    );
  }
}
