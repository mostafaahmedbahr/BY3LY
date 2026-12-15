import 'package:dartz/dartz.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/pause_resume_ad_model.dart';
import '../models/product_details_model.dart';
import '../models/rate_product_request.dart';
import 'product_details_repo.dart';

class ProductDetailsRepoImpl implements ProductDetailsRepo {
  ProductDetailsRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, ProductDetailsModel>> getProductDetailsData({
    required int productId,
    required String type,
  }) async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.productDetials,
        query: {'product_id': productId, 'type': type},
      );
      return right(ProductDetailsModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, GeneralModel>> rateProduct(
    RateProductRequest request,
  ) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.rateProduct,
        data: request.toJson(),
      );
      return right(GeneralModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, PauseResumeAdModel>> pauseAd({required int adId}) =>
      _changePauseState(EndPoints.pauseAd, adId);

  @override
  Future<Either<Failure, PauseResumeAdModel>> resumeAd({required int adId}) =>
      _changePauseState(EndPoints.resumeAd, adId);

  Future<Either<Failure, PauseResumeAdModel>> _changePauseState(
    String endPoint,
    int adId,
  ) async {
    try {
      final response = await _apiService.postData(
        endPoint: endPoint,
        data: {'ad_id': adId},
      );
      return right(PauseResumeAdModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }
}
