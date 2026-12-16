import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/all_sub_categories_model.dart';
import 'all_sub_categories_repo.dart';

class AllSubCategoriesRepoImpl implements AllSubCategoriesRepo {
  AllSubCategoriesRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, AllSubCategoriesModel>> getSubCategories({
    required int categoryId,
  }) async {
    try {
      final response = await apiService.getData(
        endPoint: EndPoints.getSubCategories,
        query: {'category_id': categoryId},
      );
      return right(AllSubCategoriesModel.fromJson(response.data));
    } on DioException catch (e) {
      logWarning('AllSubCategoriesRepoImpl getSubCategories($categoryId): $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning(
        'AllSubCategoriesRepoImpl getSubCategories($categoryId): $e\n$s',
      );
      return left(handleError(e));
    }
  }
}
