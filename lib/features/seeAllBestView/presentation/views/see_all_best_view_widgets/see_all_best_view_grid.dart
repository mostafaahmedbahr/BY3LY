import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/search_filter_cache.dart';
import 'package:by3ly/features/seeAllBestView/data/models/see_all_best_view_model.dart';
import 'package:by3ly/features/seeAllBestView/presentation/view_model/see_all_best_view_cubit.dart';
import 'package:by3ly/features/seeAllBestView/presentation/view_model/see_all_best_view_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'see_all_best_view_grid_item.dart';
import 'see_all_best_view_shimmer.dart';

/// Grid of the most-viewed ads with a local search box on top.
class SeeAllBestViewGrid extends StatefulWidget {
  const SeeAllBestViewGrid({super.key});

  @override
  State<SeeAllBestViewGrid> createState() => _SeeAllBestViewGridState();
}

class _SeeAllBestViewGridState extends State<SeeAllBestViewGrid> {
  final _searchController = TextEditingController();
  final _debounce = SearchDebouncer();
  final _filteredCache = FilteredListCache<Products>();

  SeeAllBestViewCubit get _cubit => context.read<SeeAllBestViewCubit>();
  bool get _isSearching => _searchController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    // Loaded only when this screen opens. A cubit that already tried (even
    // with an error) is left to its own retry.
    if (!_cubit.hasLoaded && _cubit.state is SeeAllBestViewInitialState) {
      _cubit.getBestViewProducts();
    }
  }

  @override
  void dispose() {
    _debounce.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Products> _filtered(List<Products> source) {
    final query = _searchController.text.trim().toLowerCase();
    final key = '$query|${FilteredListCache.sourceKey(source)}';
    return _filteredCache.get(key, () {
      if (query.isEmpty) return source;
      return source.where((p) {
        return (p.name ?? '').toLowerCase().contains(query) ||
            (p.desc ?? '').toLowerCase().contains(query) ||
            (p.price ?? '').toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SeeAllBestViewCubit, SeeAllBestViewStates>(
      builder: (context, state) {
        if (state is SeeAllBestViewLoadingState) {
          return const SeeAllBestViewShimmer();
        }
        if (state is SeeAllBestViewErrorState) {
          return CustomErrorWidget(
            error: state.error,
            onTap: _cubit.getBestViewProducts,
          );
        }
        final products = _filtered(_cubit.products);
        return Column(
          children: [
            _buildSearchField(),
            const SizedBox(height: 12),
            Expanded(
              child: products.isEmpty ? _buildEmpty() : _buildGrid(products),
            ),
            if (_cubit.hasMore) _buildSeeMoreButton(state),
            if (state is SeeAllBestViewPaginationErrorState)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  state.error,
                  style: const TextStyle(
                    color: AppColors.redColor,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField() {
    return CustomTextFormField(
      controller: _searchController,
      keyboardType: TextInputType.text,
      hintText: context.tr(LocaleKeys.searchWithBy3ly),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SvgPicture.asset(AppImages.search),
      ),
      suffixIcon: _isSearching
          ? IconButton(
              icon: const Icon(Icons.clear, size: 20),
              onPressed: () {
                _debounce.cancel();
                setState(_searchController.clear);
              },
            )
          : null,
      onChanged: (_) => _debounce(() => setState(() {})),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 56,
            color: context.colors.border,
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              _isSearching
                  ? LocaleKeys.noResults
                  : LocaleKeys.noProductsInSection,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Products> products) {
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        // Fixed height instead of ratio — avoids vertical overflows on
        // narrow screens.
        mainAxisExtent: 235,
      ),
      itemCount: products.length,
      itemBuilder: (_, index) =>
          SeeAllBestViewGridItem(product: products[index]),
    );
  }

  Widget _buildSeeMoreButton(SeeAllBestViewStates state) {
    final isPaginating = state is SeeAllBestViewPaginatingState;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton(
        onPressed: isPaginating ? null : _cubit.loadMore,
        child: isPaginating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(context.tr(LocaleKeys.seeMore)),
      ),
    );
  }
}
