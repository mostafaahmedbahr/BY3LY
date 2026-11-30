import 'package:flutter/material.dart';

import '../../../data/models/home_model.dart';
import 'latest_products_list_item.dart';

/// Lazy grid for the home "Latest" section — same metrics as best-view so
/// both sections read as one continuous catalogue.
class LatestProductsList extends StatelessWidget {
  const LatestProductsList({super.key, required this.latest});

  final List<Latest> latest;

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 235,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => LatestProductsListItem(latest: latest[index]),
        childCount: latest.length,
      ),
    );
  }
}
