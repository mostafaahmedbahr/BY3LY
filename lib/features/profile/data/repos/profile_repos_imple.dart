import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/logout_model.dart';
import '../models/profile_data_model.dart';
import 'profile_repos.dart';

class ProfileRepoImpl implements ProfileRepos {
  ProfileRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, ProfileModel>> getProfileData() =>
      _guard('getProfileData', () async {
        final response = await apiService.getData(
          endPoint: EndPoints.getProfileData,
        );
        return ProfileModel.fromJson(response.data);
      });

  @override
  Future<Either<Failure, LogoutModel>> logout() => _guard('logout', () async {
    final response = await apiService.postData(endPoint: EndPoints.logout);
    return LogoutModel.fromJson(response.data);
  });

  Future<Either<Failure, T>> _guard<T>(
    String name,
    Future<T> Function() call,
  ) async {
    try {
      return right(await call());
    } on DioException catch (e) {
      logWarning('ProfileRepoImpl $name error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('ProfileRepoImpl $name error: $e\n$s');
      return left(handleError(e));
    }
  }
}
