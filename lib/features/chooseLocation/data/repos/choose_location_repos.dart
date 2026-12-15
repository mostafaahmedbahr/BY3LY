import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

import '../models/choose_location_model.dart';
import '../models/cities_centers_model.dart';

abstract class ChooseLocationRepos {
  /// Every governorate with its centers.
  Future<Either<Failure, AllCitiesAndCentersModel>> getCities();

  /// Saves the user's governorate and center.
  Future<Either<Failure, ChooseLocationModel>> saveLocation({
    required int cityId,
    required int centerId,
  });
}
