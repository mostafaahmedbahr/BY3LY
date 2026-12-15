import 'package:dartz/dartz.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../models/product_seller_model.dart';
import 'product_seller_repo.dart';

class ProductSellerRepoImpl implements ProductSellerRepo {
  ProductSellerRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, ProductSellerModel>> getProductSellerData({
    required int sellerId,
    int page = 1,
  }) async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.sellerProduct,
        query: {'seller_id': sellerId, 'page': page},
      );
      return right(ProductSellerModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }
}
