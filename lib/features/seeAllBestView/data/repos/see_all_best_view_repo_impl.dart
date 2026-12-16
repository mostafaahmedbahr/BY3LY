import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/seeAllBestView/data/models/see_all_best_view_model.dart';
import 'package:by3ly/features/seeAllBestView/data/repos/see_all_best_view_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class SeeAllBestViewRepoImpl implements SeeAllBestViewRepo {
  SeeAllBestViewRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, SeeAllBestViewModel>> getBestViewProducts({
    int page = 1,
  }) async {
    try {
      final response = await apiService.getData(
        endPoint: EndPoints.bestAllView,
        query: {"page": page},
      );
      final result = SeeAllBestViewModel.fromJson(response.data);
      logWarning(
        'SeeAllBestViewRepo: ${(result.data?.products ?? []).length} products',
      );
      return right(result);
    } catch (e, s) {
      logWarning('SeeAllBestViewRepo error: $e');
      logWarning(s.toString());
      if (e is DioException) return left(ServerFailure.fromDioError(e));
      return left(handleError(e));
    }
  }
}
