import 'package:dartz/dartz.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../models/settings_model.dart';
import '../models/update_settings_request.dart';
import 'privacy_repo.dart';

class PrivacyRepoImpl implements PrivacyRepo {
  PrivacyRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, SettingsModel>> getSettings() async {
    try {
      final response = await _apiService.getData(endPoint: EndPoints.settings);
      return right(SettingsModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, SettingsModel>> updateSettings(
    UpdateSettingsRequest request,
  ) async {
    try {
      final response = await _apiService.patchData(
        endPoint: EndPoints.settings,
        data: request.toJson(),
      );
      return right(SettingsModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }
}
