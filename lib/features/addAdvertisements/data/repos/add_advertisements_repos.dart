import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/ad_publishing_settings_model.dart';
import '../models/ad_request.dart';

abstract class AddAdvertisementsRepos {
  /// Creates an ad. [payment] is omitted when the subscription package
  /// covers the publish.
  Future<Either<Failure, GeneralModel>> addNewAd(
    AdRequest request, {
    AdPayment? payment,
  });

  /// Updates the ad [adId]. The server replaces its images with the uploaded
  /// ones, so [AdRequest.keptImageUrls] are downloaded and sent again; when
  /// one of them can't be, nothing is saved.
  Future<Either<Failure, GeneralModel>> editAd(int adId, AdRequest request);

  /// Republishes the expired ad [adId], paid like a new one.
  Future<Either<Failure, GeneralModel>> republishAd(
    int adId, {
    AdPayment? payment,
  });

  /// The fixed publishing fee and the transfer accounts it can be paid to.
  Future<Either<Failure, AdPublishingSettingsModel>> getAdPublishingSettings();
}
