import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/home_model.dart';
import 'home_widgets/home_product_card.dart';
import 'home_widgets/searchable_products_grid.dart';

/// "See all" page of a home section: the same product cards as on home,
/// with the local search box used by the most-viewed page.
class AllProductsView extends StatelessWidget {
  const AllProductsView._({
    required this.titleKey,
    required this.icon,
    required this.products,
    this.isAds = false,
  });

  const AllProductsView.latest({required List<HomeProduct> latest})
    : this._(
        titleKey: LocaleKeys.latest,
        icon: Icons.fiber_new_rounded,
        products: latest,
      );

  const AllProductsView.ads({required List<HomeProduct> ads})
    : this._(
        titleKey: LocaleKeys.ads,
        icon: Icons.campaign_rounded,
        products: ads,
        isAds: true,
      );

  final String titleKey;
  final IconData icon;
  final List<HomeProduct> products;
  final bool isAds;

  static List<String> _searchableText(HomeProduct p) => [
    p.name ?? '',
    p.desc ?? '',
    p.description ?? '',
    p.price ?? '',
    p.location ?? '',
    p.type ?? '',
    p.model ?? '',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: premiumAppBar(title: context.tr(titleKey), icon: icon),
      body: SearchableProductsGrid<HomeProduct>(
        items: products,
        itemBuilder: (product) => isAds
            ? HomeProductCard.ad(product: product)
            : HomeProductCard(product: product),
        searchableText: _searchableText,
      ),
    );
  }
}
