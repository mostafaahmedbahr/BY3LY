import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/features/productSeller/data/repos/product_seller_repo.dart';
import 'package:by3ly/features/productSeller/data/repos/product_seller_repo_impl.dart';
import 'package:by3ly/features/productSeller/presentation/view_model/product_seller_cubit.dart';
import 'package:by3ly/features/productSeller/presentation/view_model/product_seller_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'seller_hero_card.dart';
import 'seller_info_panel.dart';
import 'seller_load_more_button.dart';
import 'seller_products_list.dart';
import 'seller_shimmer.dart';
import 'seller_tab_buttons.dart';

/// The seller page content: hero, tabs and the selected tab's section
/// (profile summary, or the products with a "see more" button).
class ProductSellerViewBody extends StatelessWidget {
  const ProductSellerViewBody({super.key, required this.sellerId, this.repo});

  final int sellerId;

  /// Tests inject a fake; null resolves [ProductSellerRepoImpl] from the
  /// service locator.
  final ProductSellerRepo? repo;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProductSellerCubit(repo ?? getIt<ProductSellerRepo>())
            ..getProductSellerData(sellerId: sellerId),
      child: BlocBuilder<ProductSellerCubit, ProductSellerStates>(
        builder: (context, state) {
          final cubit = context.read<ProductSellerCubit>();
          final seller = cubit.seller;

          if (seller == null) {
            if (state is GetProductSellerDataErrorState) {
              return CustomErrorWidget(
                error: state.error,
                onTap: () => cubit.getProductSellerData(sellerId: sellerId),
              );
            }
            return const SellerShimmer();
          }

          final tab = cubit.selectedTab;
          return SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      SellerHeroCard(seller: seller, sellerId: sellerId),
                      const SizedBox(height: 16),
                      const SellerTabButtons(),
                      const SizedBox(height: 14),
                      if (tab == SellerTab.profile)
                        SellerInfoPanel(seller: seller),
                    ],
                  ),
                ),
                if (tab.showsProducts) ...[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SellerProductsList(products: cubit.products),
                  ),
                  if (cubit.hasMore)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: SellerLoadMoreButton(
                          isLoading: cubit.isLoadingMore,
                          onPressed: cubit.loadMore,
                        ),
                      ),
                    ),
                  if (state is GetProductSellerDataPaginationErrorState)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          state.error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.redColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }
}
