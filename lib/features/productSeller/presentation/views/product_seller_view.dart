import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

import 'seller_widgets/seller_app_bar.dart';
import 'seller_widgets/seller_view_body.dart';

/// The seller profile page: brand app bar over the seller's hero, tabs and
/// products.
class ProductSellerView extends StatelessWidget {
  const ProductSellerView({super.key, required this.sellerId});

  final int sellerId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: const SellerAppBar(),
      body: ProductSellerViewBody(sellerId: sellerId),
    );
  }
}
