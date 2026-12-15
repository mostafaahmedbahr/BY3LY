import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../models/legal_content_model.dart';
import 'legal_content_repo.dart';

class LegalContentRepoImpl implements LegalContentRepo {
  LegalContentRepoImpl(this._apiService);

  final ApiService _apiService;

  static String _endPoint(LegalContentType type) => switch (type) {
    LegalContentType.about => EndPoints.about,
    LegalContentType.terms => EndPoints.terms,
    LegalContentType.privacy => EndPoints.privacy,
  };

  @override
  Future<Either<Failure, LegalContentModel>> getLegalContent(
    LegalContentType type,
  ) async {
    final endPoint = _endPoint(type);
    try {
      final response = await _apiService.getData(endPoint: endPoint);
      return right(LegalContentModel.fromJson(response.data));
    } catch (e, s) {
      logWarning('LegalContentRepoImpl($endPoint) error: $e\n$s');
      return left(
        e is DioException
            ? ServerFailure.fromDioError(e)
            : ServerFailure(e.toString()),
      );
    }
  }
}
