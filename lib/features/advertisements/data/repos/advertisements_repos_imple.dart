import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/my_ads_data_model.dart';
import '../models/pause_resume_ad_model.dart';
import '../models/republish_advice_model.dart';
import 'advertisements_repos.dart';

class AdvertisementsRepoImpl implements AdvertisementsRepo {
  AdvertisementsRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, MyAdsDataModel>> getMyAdsData({
    int page = 1,
    int perPage = 10,
  }) => _guard('getMyAdsData', () async {
    final response = await apiService.getData(
      endPoint: EndPoints.myAds,
      query: {'page': page, 'per_page': perPage},
    );
    return MyAdsDataModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, GeneralModel>> deleteAd({required int adId}) =>
      _guard('deleteAd', () async {
        final response = await apiService.postData(
          endPoint: EndPoints.deleteAds,
          data: {'ad_id': adId},
        );
        return GeneralModel.fromJson(response.data);
      });

  @override
  Future<Either<Failure, PauseResumeAdModel>> pauseAd({required int adId}) =>
      _guard('pauseAd', () => _postPauseState(EndPoints.pauseAd, adId));

  @override
  Future<Either<Failure, PauseResumeAdModel>> resumeAd({required int adId}) =>
      _guard('resumeAd', () => _postPauseState(EndPoints.resumeAd, adId));

  @override
  Future<Either<Failure, RepublishAdviceModel>> getRepublishAdvice({
    required int adId,
  }) => _guard('getRepublishAdvice', () async {
    final response = await apiService.getData(
      endPoint: EndPoints.adRepublishAdvice,
      query: {'ad_id': adId},
    );
    return RepublishAdviceModel.fromJson(response.data);
  });

  Future<PauseResumeAdModel> _postPauseState(String endPoint, int adId) async {
    final response = await apiService.postData(
      endPoint: endPoint,
      data: {'ad_id': adId},
    );
    return PauseResumeAdModel.fromJson(response.data);
  }

  Future<Either<Failure, T>> _guard<T>(
    String name,
    Future<T> Function() call,
  ) async {
    try {
      return right(await call());
    } on DioException catch (e) {
      logWarning('AdvertisementsRepoImpl $name error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('AdvertisementsRepoImpl $name error: $e\n$s');
      return left(handleError(e));
    }
  }
}
