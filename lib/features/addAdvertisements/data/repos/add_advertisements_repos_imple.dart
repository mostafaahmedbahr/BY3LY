import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/ad_publishing_settings_model.dart';
import '../models/ad_request.dart';
import 'add_advertisements_repos.dart';

class AddAdvertisementsRepoImpl implements AddAdvertisementsRepos {
  AddAdvertisementsRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, GeneralModel>> addNewAd(
    AdRequest request, {
    AdPayment? payment,
  }) => _guard('addNewAd', () async {
    final formData = FormData.fromMap({
      ...request.toFields(),
      ...?payment?.toFields(),
    });
    formData.files.addAll(await request.imageFiles());
    if (payment != null) formData.files.addAll(await payment.files());
    return _post(EndPoints.addNewAds, formData);
  });

  @override
  Future<Either<Failure, GeneralModel>> editAd(int adId, AdRequest request) =>
      _guard('editAd', () async {
        final formData = FormData.fromMap({
          'ad_id': adId,
          ...request.toFields(),
        });
        formData.files.addAll(await request.imageFiles());
        return _post(EndPoints.editAd, formData);
      });

  @override
  Future<Either<Failure, GeneralModel>> republishAd(
    int adId, {
    AdPayment? payment,
  }) => _guard('republishAd', () async {
    final formData = FormData.fromMap({'ad_id': adId, ...?payment?.toFields()});
    if (payment != null) formData.files.addAll(await payment.files());
    return _post(EndPoints.republishAd, formData);
  });

  @override
  Future<Either<Failure, AdPublishingSettingsModel>>
  getAdPublishingSettings() => _guard('getAdPublishingSettings', () async {
    final response = await apiService.getData(
      endPoint: EndPoints.adPublishingSettings,
    );
    return AdPublishingSettingsModel.fromJson(response.data);
  });

  Future<GeneralModel> _post(String endPoint, FormData data) async {
    final response = await apiService.postData(endPoint: endPoint, data: data);
    return GeneralModel.fromJson(response.data);
  }

  Future<Either<Failure, T>> _guard<T>(
    String name,
    Future<T> Function() call,
  ) async {
    try {
      return right(await call());
    } on DioException catch (e) {
      logWarning('AddAdvertisementsRepoImpl $name error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('AddAdvertisementsRepoImpl $name error: $e\n$s');
      return left(handleError(e));
    }
  }
}
