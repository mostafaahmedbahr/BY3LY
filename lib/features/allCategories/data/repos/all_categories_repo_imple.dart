import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/all_categories_model.dart';
import 'all_categories_repo.dart';

class AllCategoriesRepoImpl implements AllCategoriesRepo {
  AllCategoriesRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, AllCategoriesModel>> getAllCategories() async {
    try {
      final response = await apiService.getData(
        endPoint: EndPoints.viewAllCategories,
      );
      return right(AllCategoriesModel.fromJson(response.data));
    } on DioException catch (e) {
      logWarning('AllCategoriesRepoImpl getAllCategories error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('AllCategoriesRepoImpl getAllCategories error: $e\n$s');
      return left(handleError(e));
    }
  }
}
