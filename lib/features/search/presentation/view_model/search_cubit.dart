import 'dart:async';

import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_widgets/products_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/all_products_search_model.dart';
import '../../data/repos/search_repos.dart';
import 'search_states.dart';

/// App-wide search data: the loaded pages and the server-side filter.
///
/// The text query typed on the screen lives in [SearchQueryCubit].
class SearchCubit extends Cubit<SearchStates> {
  SearchCubit(this.searchRepos) : super(SearchInitialState()) {
    // An ad was deleted / paused / resumed / published → reload so the
    // list never shows stale ads.
    _adsChangesSub = AdsChanges.stream.listen((_) {
      if (hasLoaded) getAllProductsForSearch();
    });
  }

  static SearchCubit get(BuildContext context) =>
      BlocProvider.of<SearchCubit>(context);

  final SearchRepos searchRepos;
  late final StreamSubscription<void> _adsChangesSub;

  /// Products of every page loaded so far.
  List<Products> products = const [];
  bool hasLoaded = false;

  int currentPage = 1;
  int lastPage = 1;
  bool isLoadingMore = false;
  bool get hasMore => currentPage < lastPage;

  ProductsFilter searchFilter = const ProductsFilter.empty();

  /// Sorted product types of the loaded pages (offered by the filter sheet).
  List<String> get availableTypes {
    final types = {
      for (final p in products)
        if ((p.type ?? '').trim().isNotEmpty) p.type!.trim(),
    };
    return types.toList()..sort();
  }

  /// Fetches page 1 unless products are already loaded or loading.
  void loadIfNeeded() {
    if (products.isEmpty && state is! SearchLoadingState) {
      getAllProductsForSearch();
    }
  }

  void applySearchFilter(ProductsFilter filter) {
    searchFilter = filter;
    emit(SearchFilterChangedState());
    getAllProductsForSearch();
  }

  void clearSearchFilter() => applySearchFilter(const ProductsFilter.empty());

  /// Loads page 1 with the current filter, replacing the list.
  Future<void> getAllProductsForSearch() async {
    currentPage = 1;
    lastPage = 1;
    emit(SearchLoadingState());

    final result = await searchRepos.getAllProductsForSearch(
      filter: searchFilter,
    );
    result.fold((failure) => _fail(failure.errMessage, loadMore: false), (
      model,
    ) {
      if (model.status != true) return _fail(model.message, loadMore: false);
      products = model.data?.products ?? const [];
      hasLoaded = true;
      _readPagination(model, requestedPage: 1);
      emit(SearchSuccessState());
    });
  }

  /// Appends the next page. Ignored while a page loads or on the last one.
  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    emit(SearchPaginatingState());

    final page = currentPage + 1;
    final result = await searchRepos.getAllProductsForSearch(
      page: page,
      filter: searchFilter,
    );
    isLoadingMore = false;
    result.fold((failure) => _fail(failure.errMessage, loadMore: true), (
      model,
    ) {
      if (model.status != true) return _fail(model.message, loadMore: true);
      products = [...products, ...?model.data?.products];
      _readPagination(model, requestedPage: page);
      emit(SearchSuccessState());
    });
  }

  void _readPagination(
    AllProductsSearchModel model, {
    required int requestedPage,
  }) {
    final pagination = model.data?.pagination;
    currentPage = pagination?.currentPage ?? requestedPage;
    lastPage = pagination?.resolvedLastPage ?? _derivedLastPage(pagination);
  }

  /// Last resort when the backend sends neither `last_page` nor `total_pages`.
  int _derivedLastPage(Pagination? pagination) {
    final total = pagination?.total;
    final perPage = pagination?.perPage ?? 0;
    if (total == null || perPage <= 0) return currentPage;
    return (total / perPage).ceil();
  }

  void _fail(String? message, {required bool loadMore}) {
    final error = message ?? 'Something went wrong';
    logWarning('SearchCubit failed: $error');
    emit(
      loadMore ? SearchPaginationErrorState(error) : SearchErrorState(error),
    );
  }

  @override
  Future<void> close() {
    _adsChangesSub.cancel();
    return super.close();
  }
}
