import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../models/banners_model.dart';
import '../models/home_model.dart';
import 'home_repo.dart';

class HomeRepoImpl implements HomeRepo {
  HomeRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, HomeModel>> getHomeData() =>
      _get('getHomeData', EndPoints.home, (json) => HomeModel.fromJson(json));

  @override
  Future<Either<Failure, BannersModel>> getBanners() => _get(
    'getBanners',
    EndPoints.getBanners,
    (json) => BannersModel.fromJson(json),
  );

  /// GETs [endPoint] and parses it, turning network and parse errors alike
  /// into a [Failure] the UI can show.
  Future<Either<Failure, T>> _get<T>(
    String label,
    String endPoint,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final response = await _apiService.getData(endPoint: endPoint);
      return right(parse(response.data));
    } catch (e, s) {
      logWarning('HomeRepoImpl $label error: $e\n$s');
      return left(
        e is DioException
            ? ServerFailure.fromDioError(e)
            : ServerFailure(e.toString()),
      );
    }
  }
}
