import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/search/data/repos/search_repos.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import '../models/all_products_search_model.dart';

class SearchReposImpl implements SearchRepos {
  SearchReposImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, AllProductsSearchModel>> getAllProductsForSearch({
    int page = 1,
    ProductsFilter? filter,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        // Server-side filter keys (`both` = no filter).
        ...?filter?.toQueryParams(),
      };
      final response = await apiService.getData(
        endPoint: EndPoints.products,
        query: query,
      );
      final result = AllProductsSearchModel.fromJson(response.data);
      logWarning(
        'SearchReposImpl page=$page query=$query '
        'lastPage=${result.data?.pagination?.resolvedLastPage ?? '-'}',
      );
      return right(result);
    } on DioException catch (e) {
      logWarning('SearchReposImpl error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('SearchReposImpl error: $e\n$s');
      return left(handleError(e));
    }
  }
}
