import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product_details_model.dart';
import '../../view_model/product_details_cubit.dart';
import 'contact_seller_button.dart';
import 'product_image.dart';
import 'product_images_list.dart';
import 'product_info_section.dart';
import 'product_seller_info.dart';
import 'product_support_actions.dart';
import 'rate_product_widget.dart';
import 'related_products_widget.dart';
import 'tips_for_your_safety.dart';

class ProductDetailsViewBody extends StatelessWidget {
  const ProductDetailsViewBody({
    super.key,
    required this.product,
    required this.relatedProducts,
    this.isOwner = false,
  });

  final Product product;
  final List<RelatedProduct> relatedProducts;

  /// True when the signed-in user owns this ad: contacting and rating the
  /// seller (yourself) are hidden.
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context.select<ProductDetailsCubit, int>(
      (cubit) => cubit.imageIndex,
    );
    final images = [
      for (final image in product.images ?? const <ProductImageItem>[])
        image.image ?? '',
    ];
    final safeIndex = images.isEmpty
        ? 0
        : selectedIndex.clamp(0, images.length - 1);
    final productId = product.id;
    final seller = product.seller;

    return ListView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      children: [
        ProductImage(
          imageUrl: images.isEmpty ? '' : images[safeIndex],
          productId: productId ?? 0,
          images: images,
          initialIndex: safeIndex,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImagesList(
                images: images,
                selectedIndex: safeIndex,
                onSelected: context.read<ProductDetailsCubit>().selectImage,
              ),
              const CustomSizedBox(height: 12),
              ProductInfoSection(product: product),
              const CustomSizedBox(height: 14),
              ProductSellerInfo(
                sellerName: seller?.name ?? '',
                sellerId: seller?.id ?? 0,
                sellerImage: seller?.image ?? '',
              ),
              if (productId != null && !isOwner) ...[
                const CustomSizedBox(height: 18),
                ContactSellerButton(productId: productId, sellerId: seller?.id),
              ],
              const CustomSizedBox(height: 16),
              if (productId != null && !isOwner)
                RateProductWidget(
                  currentRate: product.rate,
                  reviewsCount: product.reviewsCount,
                ),
              if (productId != null) const CustomSizedBox(height: 16),
              const CustomSizedBox(height: 4),
              Text(
                context.tr(LocaleKeys.aboutProduct),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: context.colors.text,
                ),
              ),
              const CustomSizedBox(height: 10),
              const TipsForYourSafety(),
              const CustomSizedBox(height: 18),
              ProductSupportActions(productId: productId, sellerId: seller?.id),
              const CustomSizedBox(height: 20),
              RelatedProductsWidget(relatedProducts: relatedProducts),
            ],
          ),
        ),
      ],
    );
  }
}
