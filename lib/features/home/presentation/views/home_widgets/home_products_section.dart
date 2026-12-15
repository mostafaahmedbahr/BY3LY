import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../../../data/models/home_model.dart';
import 'home_products_grid.dart';
import 'section_header.dart';

/// Home product section (best-view, latest) emitted as slivers so the parent
/// CustomScrollView keeps the grid lazy. "See all" opens [seeAllPage].
class HomeProductsSection extends StatelessWidget {
  const HomeProductsSection({
    super.key,
    required this.title,
    required this.products,
    required this.seeAllPage,
  });

  final String title;
  final List<HomeProduct> products;
  final Widget Function() seeAllPage;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 20),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionHeader(
                title: title,
                actionLabel: context.tr(LocaleKeys.seeAll),
                onAction: () => Navigator.push(
                  context,
                  PageTransition(
                    type: PageTransitionType.fade,
                    child: seeAllPage(),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: HomeProductsGrid(products: products),
          ),
        ],
      ),
    );
  }
}
