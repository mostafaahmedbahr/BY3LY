import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/product_seller_model.dart';

abstract class ProductSellerRepo {
  /// The seller [sellerId] with page [page] (1-based) of their products.
  Future<Either<Failure, ProductSellerModel>> getProductSellerData({
    required int sellerId,
    int page = 1,
  });
}
