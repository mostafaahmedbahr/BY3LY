import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../models/how_to_make_purchase_model.dart';
import 'how_to_make_purchase_repo.dart';

class HowToMakePurchaseRepoImpl implements HowToMakePurchaseRepo {
  HowToMakePurchaseRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, HowToMakePurchaseModel>> getInstructions() async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.purchaseInstructions,
      );
      return right(HowToMakePurchaseModel.fromJson(response.data));
    } catch (e, s) {
      logWarning('HowToMakePurchaseRepoImpl getInstructions error: $e\n$s');
      return left(
        e is DioException
            ? ServerFailure.fromDioError(e)
            : ServerFailure(e.toString()),
      );
    }
  }
}
