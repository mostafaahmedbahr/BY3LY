import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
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

/// Most-viewed ads grid with a local search box. The next page loads as the
/// user nears the bottom of the grid.
class SeeAllBestViewGrid extends StatefulWidget {
  const SeeAllBestViewGrid({super.key});

  static const double searchGap = 12;

  /// Fixed height instead of a ratio — avoids vertical overflows on narrow
  /// screens. Shared with the skeleton.
  static const gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    mainAxisExtent: 235,
  );

  @override
  State<SeeAllBestViewGrid> createState() => _SeeAllBestViewGridState();
}

class _SeeAllBestViewGridState extends State<SeeAllBestViewGrid> {
  /// Start the next page this far before the end of the grid.
  static const double _loadMoreThreshold = 400;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _debounce = SearchDebouncer();
  final _filteredCache = FilteredListCache<Products>();

  SeeAllBestViewCubit get _cubit => SeeAllBestViewCubit.get(context);
  bool get _isSearching => _searchController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_maybeLoadMore);
    // Loaded only when the screen opens. A cubit that already tried (even
    // with an error) is left to its own retry.
    if (!_cubit.hasLoaded && _cubit.state is SeeAllBestViewInitialState) {
      _cubit.getBestViewProducts();
    }
  }

  @override
  void dispose() {
    _debounce.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Also runs after each build, so a first page too short to scroll still
  /// pulls in the next one. Skipped after a failed page until the user retries.
  void _maybeLoadMore() {
    if (!_scrollController.hasClients || !_cubit.hasMore) return;
    if (_cubit.state is SeeAllBestViewPaginationErrorState) return;
    final position = _scrollController.position;
    if (position.extentAfter < _loadMoreThreshold) _cubit.loadMore();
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
        if (state is SeeAllBestViewLoadingState ||
            state is SeeAllBestViewInitialState) {
          return const SeeAllBestViewShimmer();
        }
        if (state is SeeAllBestViewErrorState) {
          return CustomErrorWidget(
            error: state.error,
            onTap: _cubit.getBestViewProducts,
          );
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _maybeLoadMore();
        });
        final products = _filtered(_cubit.products);
        return Column(
          children: [
            _buildSearchField(),
            const SizedBox(height: SeeAllBestViewGrid.searchGap),
            Expanded(
              child: products.isEmpty
                  ? _buildEmpty()
                  : CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverGrid.builder(
                          gridDelegate: SeeAllBestViewGrid.gridDelegate,
                          itemCount: products.length,
                          itemBuilder: (_, index) =>
                              SeeAllBestViewGridItem(product: products[index]),
                        ),
                        SliverToBoxAdapter(child: _buildFooter(state)),
                      ],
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
          Icon(Icons.inventory_2_outlined, size: 56, color: AppColors.border),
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

  /// Spinner while the next page loads; the error with a retry if it failed.
  Widget _buildFooter(SeeAllBestViewStates state) {
    if (state is SeeAllBestViewPaginatingState) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (state is SeeAllBestViewPaginationErrorState) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              state.error,
              style: const TextStyle(color: Colors.red, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            TextButton.icon(
              onPressed: _cubit.loadMore,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.tr(LocaleKeys.retry)),
            ),
          ],
        ),
      );
    }
    return const SizedBox(height: 12);
  }
}
