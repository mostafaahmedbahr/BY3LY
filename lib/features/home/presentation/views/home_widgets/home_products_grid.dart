import 'package:flutter/material.dart';

import '../../../data/models/home_model.dart';
import 'home_product_card.dart';

/// Grid metrics shared by the home sections, their "see all" pages and the
/// loading skeleton, so they all read as one continuous catalogue.
///
/// A fixed height instead of an aspect ratio: card content height is mostly
/// constant, so a ratio either overflows on narrow screens or leaves dead
/// space on wide ones.
const homeProductGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
  mainAxisExtent: 235,
);

/// Lazy product grid for a home section: a [SliverGrid] only builds the
/// cards actually on screen.
class HomeProductsGrid extends StatelessWidget {
  const HomeProductsGrid({super.key, required this.products});

  final List<HomeProduct> products;

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: homeProductGridDelegate,
      delegate: SliverChildBuilderDelegate(
        (context, index) => HomeProductCard(product: products[index]),
        childCount: products.length,
      ),
    );
  }
}
