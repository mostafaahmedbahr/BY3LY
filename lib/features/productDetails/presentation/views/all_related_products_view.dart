import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/product_details_model.dart';
import 'product_details_widgets/all_related_products_view_body.dart';

/// Every product related to the one on the details page.
class AllRelatedProductsView extends StatelessWidget {
  const AllRelatedProductsView({super.key, required this.relatedProducts});

  final List<RelatedProduct> relatedProducts;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: premiumAppBar(
        title: context.tr(LocaleKeys.likesProduct),
        icon: Icons.auto_awesome_rounded,
      ),
      body: AllRelatedProductsViewBody(relatedProducts: relatedProducts),
    );
  }
}
