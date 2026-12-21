import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/my_ads_data_model.dart';
import '../models/pause_resume_ad_model.dart';
import '../models/republish_advice_model.dart';

/// The seller's own ads: list, delete, pause and resume.
abstract class AdvertisementsRepo {
  Future<Either<Failure, MyAdsDataModel>> getMyAdsData({
    int page = 1,
    int perPage = 10,
  });

  Future<Either<Failure, GeneralModel>> deleteAd({required int adId});

  /// Hides the ad from other users.
  Future<Either<Failure, PauseResumeAdModel>> pauseAd({required int adId});

  /// Makes a paused ad visible to other users again.
  Future<Either<Failure, PauseResumeAdModel>> resumeAd({required int adId});

  /// Tips to improve an expired or paused ad before bringing it back.
  Future<Either<Failure, RepublishAdviceModel>> getRepublishAdvice({
    required int adId,
  });
}
