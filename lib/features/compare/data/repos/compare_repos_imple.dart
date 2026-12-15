import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';

import '../models/compare_json.dart';
import '../models/compare_model.dart';
import 'compare_repos.dart';

/// Asks the compare endpoint first. When it fails, or does not return every
/// requested product, the products are loaded one by one from the details
/// endpoint instead, so the picked products always show.
class CompareReposImpl implements CompareRepos {
  CompareReposImpl(this._apiService, this._detailsRepo);

  final ApiService _apiService;
  final ProductDetailsRepo _detailsRepo;

  @override
  Future<Either<Failure, List<CompareProduct>>> compareProducts({
    required List<int> productIds,
  }) async {
    final fromCompare = await _fromCompareEndpoint(productIds);
    final complete = fromCompare.fold(
      (_) => null,
      (products) => _inOrder(products, productIds),
    );
    if (complete != null) return right(complete);

    logWarning('CompareReposImpl: compare endpoint incomplete, using details');
    List<CompareProduct> loaded;
    try {
      loaded = await _fromDetails(productIds);
    } catch (e) {
      logWarning('CompareReposImpl: details fallback failed: $e');
      loaded = const [];
    }
    final fromDetails = _inOrder(loaded, productIds);
    if (fromDetails != null) return right(fromDetails);

    return left(
      fromCompare.fold(
        (failure) => failure,
        (_) => ServerFailure(LocaleKeys.errorUnexpected.tr()),
      ),
    );
  }

  Future<Either<Failure, List<CompareProduct>>> _fromCompareEndpoint(
    List<int> productIds,
  ) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.compareProducts,
        data: {'product_ids': productIds},
      );
      final model = CompareModel.fromJson(readMap(response.data) ?? const {});
      if (!model.isSuccess) {
        return left(ServerFailure(_messageOr(model.message)));
      }
      return right(model.products);
    } catch (e) {
      return left(handleError(e));
    }
  }

  Future<List<CompareProduct>> _fromDetails(List<int> productIds) async {
    final results = await Future.wait(
      productIds.map(
        (id) => _detailsRepo.getProductDetailsData(productId: id, type: 'home'),
      ),
    );
    return [
      for (final result in results)
        ...result.fold((_) => const <CompareProduct>[], (details) {
          final product = details.data?.product;
          return product == null
              ? const <CompareProduct>[]
              : [CompareProduct.fromJson(product.toJson())];
        }),
    ];
  }

  /// [products] sorted to match [ids], or null when any id is missing.
  List<CompareProduct>? _inOrder(List<CompareProduct> products, List<int> ids) {
    final byId = {for (final p in products) p.id: p};
    final ordered = ids.map((id) => byId[id]).whereType<CompareProduct>();
    return ordered.length == ids.length ? ordered.toList() : null;
  }

  String _messageOr(String? message) =>
      (message == null || message.trim().isEmpty)
      ? LocaleKeys.errorUnexpected.tr()
      : message;
}
