import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' show Response;

import '../models/choose_location_model.dart';
import '../models/cities_centers_model.dart';
import '../models/location_json.dart';
import 'choose_location_repos.dart';

class ChooseLocationReposImpl implements ChooseLocationRepos {
  ChooseLocationReposImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, AllCitiesAndCentersModel>> getCities() => _guard(
    () => _apiService.getData(endPoint: EndPoints.getCities),
    AllCitiesAndCentersModel.fromJson,
  );

  @override
  Future<Either<Failure, ChooseLocationModel>> saveLocation({
    required int cityId,
    required int centerId,
  }) => _guard(
    () => _apiService.postData(
      endPoint: EndPoints.addLocation,
      data: {'city_id': cityId, 'center_id': centerId},
    ),
    ChooseLocationModel.fromJson,
  );

  Future<Either<Failure, T>> _guard<T>(
    Future<Response> Function() request,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    try {
      final response = await request();
      return right(parse(readMap(response.data) ?? const {}));
    } catch (e) {
      return left(handleError(e));
    }
  }
}
