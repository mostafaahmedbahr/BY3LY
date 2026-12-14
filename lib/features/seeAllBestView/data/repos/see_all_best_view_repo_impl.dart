import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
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
      return right(SeeAllBestViewModel.fromJson(response.data));
    } on DioException catch (e) {
      logWarning('SeeAllBestViewRepo error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('SeeAllBestViewRepo error: $e\n$s');
      return left(ServerFailure(e.toString()));
    }
  }
}
