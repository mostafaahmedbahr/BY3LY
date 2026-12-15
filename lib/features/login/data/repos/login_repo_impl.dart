import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/extensions/log.dart';
import '../models/login_model.dart';
import '../models/login_request.dart';
import 'login_repo.dart';

class LoginRepoImpl implements LoginRepo {
  LoginRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, LoginModel>> login(LoginRequest request) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.login,
        data: json.encode(request.toJson()),
      );
      final result = LoginModel.fromJson(response.data);
      logWarning(
        'LoginRepoImpl login: status=${result.status} '
        'isActive=${result.data?.isActive}',
      );
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, String>> resetPassword({required String email}) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.resetPassword,
        data: json.encode({'email': email}),
      );
      final body = response.data;
      final message = body is Map ? body['message']?.toString() ?? '' : '';
      if (body is Map && body['status'] == false) {
        return left(ServerFailure(message));
      }
      return right(message);
    } catch (e) {
      return left(handleError(e));
    }
  }
}
