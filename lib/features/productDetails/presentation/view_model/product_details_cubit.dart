import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../lang/locale_keys.dart';
import '../../data/models/product_details_model.dart';
import '../../data/models/rate_product_request.dart';
import '../../data/repos/product_details_repo.dart';
import 'product_details_states.dart';

/// One product's details page: the product, its gallery selection, rating
/// and, for the seller's own ad, pause / resume. Provided per route.
class ProductDetailsCubit extends Cubit<ProductDetailsStates> {
  ProductDetailsCubit(this.productDetailsRepo)
    : super(ProductDetailsInitialState());

  static ProductDetailsCubit get(BuildContext context) =>
      BlocProvider.of<ProductDetailsCubit>(context);

  final ProductDetailsRepo productDetailsRepo;

  // ----- Details -----

  ProductDetailsData? _data;

  /// The product as last loaded; null before the first successful load.
  Product? get product => _data?.product;

  List<RelatedProduct> get relatedProducts =>
      _data?.relatedProducts ?? const [];

  int? _productId;
  String _type = 'home';
  bool _isLoading = false;

  /// Loads the product, remembering [productId] and [type] for [refresh] and
  /// [rateProduct]. A failed reload keeps the product already shown.
  Future<void> getProductDetailsData({
    required int productId,
    required String type,
  }) async {
    _productId = productId;
    _type = type;
    if (_isLoading) return;
    _isLoading = true;
    emit(GetProductDetailsDataLoadingState());

    final result = await productDetailsRepo.getProductDetailsData(
      productId: productId,
      type: type,
    );
    _isLoading = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning(
          'ProductDetailsCubit getProductDetailsData failed: '
          '${failure.errMessage}',
        );
        emit(GetProductDetailsDataErrorState(failure.errMessage));
      },
      (model) {
        final loaded = model.data;
        if (model.status != true || loaded?.product == null) {
          emit(
            GetProductDetailsDataErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        _data = loaded;
        emit(GetProductDetailsDataSuccessState());
      },
    );
  }

  /// Reloads the product last requested; does nothing before the first load.
  Future<void> refresh() async {
    final productId = _productId;
    if (productId == null) return;
    await getProductDetailsData(productId: productId, type: _type);
  }

  // ----- Gallery -----

  int _imageIndex = 0;

  /// The gallery image shown large; may exceed the image count after a
  /// reload, so clamp it before use.
  int get imageIndex => _imageIndex;

  void selectImage(int index) {
    _imageIndex = index;
    emit(ProductDetailsImageChangedState());
  }

  // ----- Rating -----

  bool _isRating = false;

  /// Rates the loaded product, then reloads it so the new rating shows.
  Future<void> rateProduct({required int rate, required String comment}) async {
    final productId = _productId;
    if (productId == null || _isRating) return;
    _isRating = true;
    emit(RateProductLoadingState());

    final result = await productDetailsRepo.rateProduct(
      RateProductRequest(productId: productId, rate: rate, comment: comment),
    );
    _isRating = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning(
          'ProductDetailsCubit rateProduct failed: ${failure.errMessage}',
        );
        emit(RateProductErrorState(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(
            RateProductErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        emit(RateProductSuccessState(model.message));
        refresh();
      },
    );
  }

  // ----- Pause / resume (seller's own ad) -----

  bool _isChangingPause = false;

  Future<void> pauseAd({required int adId}) =>
      _changePauseState(adId: adId, pause: true);

  Future<void> resumeAd({required int adId}) =>
      _changePauseState(adId: adId, pause: false);

  /// Pauses or resumes the ad, then updates the loaded product locally so the
  /// page reflects the new state without another request.
  Future<void> _changePauseState({
    required int adId,
    required bool pause,
  }) async {
    if (_isChangingPause) return;
    _isChangingPause = true;
    emit(PauseResumeAdLoadingState());

    final result = pause
        ? await productDetailsRepo.pauseAd(adId: adId)
        : await productDetailsRepo.resumeAd(adId: adId);
    _isChangingPause = false;
    if (isClosed) return;

    result.fold(
      (failure) {
        logWarning(
          'ProductDetailsCubit ${pause ? 'pauseAd' : 'resumeAd'} failed: '
          '${failure.errMessage}',
        );
        emit(PauseResumeAdErrorState(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(
            PauseResumeAdErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        final isPaused = model.data?.isPaused ?? pause;
        product?.isPaused = isPaused;
        emit(
          PauseResumeAdSuccessState(isPaused: isPaused, message: model.message),
        );
        AdsChanges.notify();
      },
    );
  }
}
