import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/all_sub_categories_products_model.dart';
import 'all_sub_categories_products_repos.dart';

class AllSubCategoriesProductsReposImpl
    implements AllSubCategoriesProductsRepos {
  AllSubCategoriesProductsReposImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, AllSubCategoriesProductsModel>>
  getAllSubCategoriesProductsData({
    required int subCategoryId,
    int page = 1,
    int perPage = 10,
    ProductsFilter filter = const ProductsFilter.empty(),
  }) => _guard('getAllSubCategoriesProductsData', () async {
    final response = await apiService.getData(
      endPoint: EndPoints.productBySubCategory,
      query: {
        'sub_category_id': subCategoryId,
        'page': page,
        'per_page': perPage,
        ...filter.toQueryParams(),
      },
    );
    return AllSubCategoriesProductsModel.fromJson(response.data);
  });

  Future<Either<Failure, T>> _guard<T>(
    String name,
    Future<T> Function() call,
  ) async {
    try {
      return right(await call());
    } on DioException catch (e) {
      logWarning('AllSubCategoriesProductsReposImpl $name error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('AllSubCategoriesProductsReposImpl $name error: $e\n$s');
      return left(handleError(e));
    }
  }
}
