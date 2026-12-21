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

  /// Updates the ad [adId]; [AdRequest.images] holds the new files only.
  Future<Either<Failure, GeneralModel>> editAd(int adId, AdRequest request);

  /// Republishes the expired ad [adId], paid like a new one.
  Future<Either<Failure, GeneralModel>> republishAd(
    int adId, {
    AdPayment? payment,
  });

  /// The fixed publishing fee and the transfer accounts it can be paid to.
  Future<Either<Failure, AdPublishingSettingsModel>> getAdPublishingSettings();
}
