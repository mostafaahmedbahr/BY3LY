import 'dart:math' as math;

import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/all_sub_categories_products_model.dart';
import '../../data/repos/all_sub_categories_products_repos.dart';
import 'all_sub_categories_products_states.dart';

/// Paged products of one sub-category, narrowed by a server-side filter.
class AllSubCategoriesProductsCubit
    extends Cubit<AllSubCategoriesProductsStates> {
  AllSubCategoriesProductsCubit(this._repo, {required this.subCategoryId})
    : super(const AllSubCategoriesProductsInitState());

  static AllSubCategoriesProductsCubit get(BuildContext context) =>
      BlocProvider.of<AllSubCategoriesProductsCubit>(context);

  /// Page size for the API and for the local fallback (when the endpoint
  /// reports no pagination and returns everything at once).
  static const int perPage = 10;

  final AllSubCategoriesProductsRepos _repo;
  final int subCategoryId;

  List<SubCategoryProduct> _products = const [];
  ProductsFilter _filter = const ProductsFilter.empty();
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoadingMore = false;

  /// Bumped by every page-1 load, so responses of an older load (or a
  /// load-more started before it) are dropped instead of mixing lists.
  int _generation = 0;

  /// Products of every page loaded so far.
  List<SubCategoryProduct> get products => _products;
  ProductsFilter get filter => _filter;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _currentPage < _lastPage;

  /// Sorted product types of the loaded pages (offered by the filter sheet).
  List<String> get availableTypes {
    final types = {
      for (final p in _products)
        if ((p.type ?? '').trim().isNotEmpty) p.type!.trim(),
    };
    return types.toList()..sort();
  }

  /// Loads page 1 with the current filter, replacing the list.
  Future<void> fetch() async {
    final generation = ++_generation;
    _products = const [];
    _currentPage = 1;
    _lastPage = 1;
    _isLoadingMore = false;
    emit(const GetAllSubCategoriesProductsLoading());
    await _loadPage(1, generation);
  }

  /// Appends the next page. Ignored while a page loads or on the last one.
  Future<void> loadMore() async {
    if (_isLoadingMore ||
        !hasMore ||
        state is GetAllSubCategoriesProductsLoading) {
      return;
    }
    _isLoadingMore = true;
    emit(const GetAllSubCategoriesProductsPaginating());
    await _loadPage(_currentPage + 1, _generation);
  }

  void applyFilter(ProductsFilter filter) {
    _filter = filter;
    fetch();
  }

  void clearFilter() => applyFilter(const ProductsFilter.empty());

  Future<void> _loadPage(int page, int generation) async {
    final result = await _repo.getAllSubCategoriesProductsData(
      subCategoryId: subCategoryId,
      page: page,
      perPage: perPage,
      filter: _filter,
    );
    if (isClosed || generation != _generation) return;

    final loadMore = page > 1;
    _isLoadingMore = false;
    result.fold((failure) => _fail(failure.errMessage, loadMore: loadMore), (
      model,
    ) {
      if (model.status != true) {
        return _fail(model.message, loadMore: loadMore);
      }
      final pageProducts = _readPage(model.data, page);
      _products = List.unmodifiable([
        if (loadMore) ..._products,
        ...pageProducts,
      ]);
      logSuccess(
        'AllSubCategoriesProductsCubit page=$_currentPage/$_lastPage '
        'products=${_products.length}',
      );
      emit(const GetAllSubCategoriesProductsSuccess());
    });
  }

  /// Updates the page counters and returns this page's products.
  List<SubCategoryProduct> _readPage(SubCategoryProductsData? data, int page) {
    final all = data?.products ?? const <SubCategoryProduct>[];
    final pagination = data?.pagination;
    if (pagination != null) {
      _currentPage = pagination.currentPage ?? page;
      _lastPage = math.max(1, pagination.lastPageOr(page));
      return all;
    }
    // The endpoint ignored `page` and sent everything: paginate locally.
    _currentPage = page;
    _lastPage = math.max(1, (all.length / perPage).ceil());
    return all.skip((page - 1) * perPage).take(perPage).toList();
  }

  void _fail(String? message, {required bool loadMore}) {
    final error = message ?? 'Something went wrong';
    logWarning('AllSubCategoriesProductsCubit failed: $error');
    emit(
      loadMore
          ? GetAllSubCategoriesProductsPaginationError(error)
          : GetAllSubCategoriesProductsError(error),
    );
  }
}
