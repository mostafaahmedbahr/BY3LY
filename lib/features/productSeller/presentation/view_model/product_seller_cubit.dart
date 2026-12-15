import 'package:by3ly/core/extensions/log.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../lang/locale_keys.dart';
import '../../data/models/product_seller_model.dart';
import '../../data/repos/product_seller_repo.dart';
import 'product_seller_states.dart';

/// The tabs of the seller page, in display order.
enum SellerTab {
  profile(LocaleKeys.sellerDataTab),
  liveAds(LocaleKeys.currentLiveAds),
  previousSales(LocaleKeys.previousSales);

  const SellerTab(this.labelKey);

  final String labelKey;

  /// Whether the tab lists the seller's products.
  bool get showsProducts => this != SellerTab.profile;
}

/// One seller's page: their profile, a paginated list of their products and
/// the selected tab. Provided per page.
class ProductSellerCubit extends Cubit<ProductSellerStates> {
  ProductSellerCubit(this.productSellerRepo)
    : super(ProductSellerInitialState());

  static ProductSellerCubit get(BuildContext context) =>
      BlocProvider.of<ProductSellerCubit>(context);

  final ProductSellerRepo productSellerRepo;

  // ----- Tabs -----

  SellerTab _selectedTab = SellerTab.profile;

  SellerTab get selectedTab => _selectedTab;

  void selectTab(SellerTab tab) {
    _selectedTab = tab;
    emit(SellerTabChangedState());
  }

  // ----- Seller and products -----

  Seller? _seller;
  List<SellerProduct> _products = const [];

  /// The seller as last loaded; null before the first successful load.
  Seller? get seller => _seller;

  /// Every product loaded so far, in page order, without duplicates.
  List<SellerProduct> get products => _products;

  int? _sellerId;
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;

  /// True while the next page is loading; a second request is ignored.
  bool get isLoadingMore => _isLoadingMore;

  /// Whether the server has pages after the last one loaded.
  bool get hasMore => _currentPage < _lastPage;

  /// Loads page 1 for [sellerId], replacing what was loaded. A failed reload
  /// keeps the seller already shown.
  Future<void> getProductSellerData({required int sellerId}) async {
    if (_isLoading) return;
    _sellerId = sellerId;
    _isLoading = true;
    emit(GetProductSellerDataLoadingState());

    final result = await productSellerRepo.getProductSellerData(
      sellerId: sellerId,
    );
    _isLoading = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning(
          'ProductSellerCubit getProductSellerData failed: '
          '${failure.errMessage}',
        );
        emit(GetProductSellerDataErrorState(failure.errMessage));
      },
      (model) {
        final loaded = model.data;
        if (model.status != true || loaded?.seller == null) {
          emit(
            GetProductSellerDataErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        _seller = loaded!.seller;
        _products = _dedupe(const [], loaded.products ?? const []);
        _applyPagination(loaded.pagination, requestedPage: 1);
        emit(GetProductSellerDataSuccessState());
      },
    );
  }

  /// Loads the next page and appends its new products. Ignored before the
  /// first load, while a load is running or once the last page is loaded.
  Future<void> loadMore() async {
    final sellerId = _sellerId;
    if (sellerId == null || _isLoading || _isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    emit(GetProductSellerDataPaginatingState());

    final page = _currentPage + 1;
    final result = await productSellerRepo.getProductSellerData(
      sellerId: sellerId,
      page: page,
    );
    _isLoadingMore = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning('ProductSellerCubit loadMore failed: ${failure.errMessage}');
        emit(GetProductSellerDataPaginationErrorState(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(
            GetProductSellerDataPaginationErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        _products = _dedupe(_products, model.data?.products ?? const []);
        _applyPagination(model.data?.pagination, requestedPage: page);
        emit(GetProductSellerDataSuccessState());
      },
    );
  }

  void _applyPagination(
    SellerPagination? pagination, {
    required int requestedPage,
  }) {
    _currentPage = pagination?.currentPage ?? requestedPage;
    _lastPage = pagination?.totalPages ?? _currentPage;
  }

  /// [existing] followed by the entries of [incoming] whose id is not
  /// already listed. Entries without an id are always kept.
  static List<SellerProduct> _dedupe(
    List<SellerProduct> existing,
    List<SellerProduct> incoming,
  ) {
    final seen = existing.map((product) => product.id).whereType<int>().toSet();
    return [
      ...existing,
      for (final product in incoming)
        if (product.id == null || seen.add(product.id!)) product,
    ];
  }
}
