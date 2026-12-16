import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/register_model.dart';
import '../models/register_request.dart';
import 'register_repo.dart';

class RegisterRepoImpl implements RegisterRepo {
  RegisterRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, RegisterModel>> register(
    RegisterRequest request,
  ) async {
    try {
      final response = await apiService.postData(
        endPoint: EndPoints.register,
        data: await request.toFormData(),
        isMultipart: true,
      );
      final result = RegisterModel.fromJson(response.data);
      logWarning(
        'RegisterRepoImpl register: '
        'status=${result.status} msg=${result.message}',
      );
      return right(result);
    } on DioException catch (e) {
      logWarning('RegisterRepoImpl register error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('RegisterRepoImpl register error: $e\n$s');
      return left(handleError(e));
    }
  }
}
