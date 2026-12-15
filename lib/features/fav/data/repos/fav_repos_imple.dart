import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:dartz/dartz.dart';

import '../models/fav_model.dart';
import 'fav_repos.dart';

class FavDataRepoImpl implements FavRepos {
  FavDataRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, FavDataModel>> getFavData() async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.favourites,
      );
      final result = FavDataModel.fromJson(response.data);
      logWarning(
        'FavDataRepoImpl getFavData: '
        '${result.data?.favourites?.length ?? 0} items',
      );
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, GeneralModel>> addProductToFav({
    required int productId,
  }) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.favourites,
        data: {'product_id': productId},
      );
      final result = GeneralModel.fromJson(response.data);
      logWarning('FavDataRepoImpl addProductToFav: status=${result.status}');
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, GeneralModel>> removeProductFromFav({
    required int productId,
  }) async {
    try {
      final response = await _apiService.deleteData(
        endPoint: EndPoints.favourites,
        query: {'product_id': productId},
      );
      final result = GeneralModel.fromJson(response.data);
      logWarning(
        'FavDataRepoImpl removeProductFromFav: status=${result.status}',
      );
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }
}
