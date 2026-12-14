import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/seeAllBestView/data/models/see_all_best_view_model.dart';
import 'package:dartz/dartz.dart';

abstract class SeeAllBestViewRepo {
  Future<Either<Failure, SeeAllBestViewModel>> getBestViewProducts({
    int page = 1,
  });
}
