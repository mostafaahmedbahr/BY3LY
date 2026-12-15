import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../models/otp_model.dart';
import '../models/resend_otp_model.dart';
import '../models/verify_otp_request.dart';
import 'otp_repo.dart';

class OtpRepoImpl implements OtpRepo {
  OtpRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, OtpModel>> verifyOtp(VerifyOtpRequest request) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.verifyCode,
        data: json.encode(request.toJson()),
      );
      return right(OtpModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, ResendOtpModel>> resendOtp({
    required String email,
  }) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.resendCode,
        data: {'email': email},
      );
      return right(ResendOtpModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }
}
