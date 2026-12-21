import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/wanted_model.dart';
import '../models/wanted_request.dart';
import 'wanted_repo.dart';

class WantedRepoImpl implements WantedRepo {
  WantedRepoImpl(this._apiService);

  final ApiService _apiService;

  static const int _perPage = 10;

  @override
  Future<Either<Failure, WantedListModel>> getWanted({
    int page = 1,
    String search = '',
    ProductsFilter filter = const ProductsFilter.empty(),
  }) => _guard('getWanted', () async {
    final response = await _apiService.getData(
      endPoint: EndPoints.wanted,
      query: {
        'page': page,
        'per_page': _perPage,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        // Requests have no price, shipping or condition to filter by.
        'category_id': ?filter.categoryId,
        'sub_category_id': ?filter.subCategoryId,
        'city_id': ?filter.cityId,
        'center_id': ?filter.centerId,
      },
    );
    return WantedListModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, WantedListModel>> getMyWanted({int page = 1}) =>
      _guard('getMyWanted', () async {
        final response = await _apiService.getData(
          endPoint: EndPoints.getMyWanted,
          query: {'page': page},
        );
        return WantedListModel.fromJson(response.data);
      });

  @override
  Future<Either<Failure, WantedDetailsModel>> getWantedDetails({
    required int wantedId,
  }) => _guard('getWantedDetails', () async {
    final response = await _apiService.getData(
      endPoint: EndPoints.wantedDetails,
      query: {'wanted_id': wantedId},
    );
    return WantedDetailsModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, GeneralModel>> addWanted(WantedRequest request) =>
      _guard('addWanted', () async {
        final formData = FormData.fromMap(request.toFields());
        formData.files.addAll(await request.imageFiles());
        final response = await _apiService.postData(
          endPoint: EndPoints.addWanted,
          data: formData,
        );
        return GeneralModel.fromJson(response.data);
      });

  @override
  Future<Either<Failure, GeneralModel>> deleteWanted({required int wantedId}) =>
      _guard('deleteWanted', () async {
        final response = await _apiService.postData(
          endPoint: EndPoints.deleteWanted,
          data: {'wanted_id': wantedId},
        );
        return GeneralModel.fromJson(response.data);
      });

  Future<Either<Failure, T>> _guard<T>(
    String name,
    Future<T> Function() call,
  ) async {
    try {
      return right(await call());
    } catch (e, s) {
      logWarning('WantedRepoImpl $name error: $e\n$s');
      return left(handleError(e));
    }
  }
}
