import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';

import 'see_all_best_view_grid.dart';

/// Skeleton with the same search bar and grid layout as [SeeAllBestViewGrid].
class SeeAllBestViewShimmer extends StatelessWidget {
  const SeeAllBestViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SimmerLoading(height: 52, raduis: 12),
        const SizedBox(height: SeeAllBestViewGrid.searchGap),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SeeAllBestViewGrid.gridDelegate,
            itemCount: 6,
            itemBuilder: (_, _) => const SimmerLoading(raduis: 12),
          ),
        ),
      ],
    );
  }
}
