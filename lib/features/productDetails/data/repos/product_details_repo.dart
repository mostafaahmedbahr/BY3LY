import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/pause_resume_ad_model.dart';
import '../models/product_details_model.dart';
import '../models/rate_product_request.dart';

abstract class ProductDetailsRepo {
  /// The product [productId] with its related products. [type] is the
  /// screen the product was opened from, e.g. `home`.
  Future<Either<Failure, ProductDetailsModel>> getProductDetailsData({
    required int productId,
    required String type,
  });

  Future<Either<Failure, GeneralModel>> rateProduct(RateProductRequest request);

  /// Temporarily hides the seller's own ad.
  Future<Either<Failure, PauseResumeAdModel>> pauseAd({required int adId});

  /// Shows the seller's own ad again after it was paused.
  Future<Either<Failure, PauseResumeAdModel>> resumeAd({required int adId});
}
