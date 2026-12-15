import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

import '../models/banners_model.dart';
import '../models/home_model.dart';

abstract class HomeRepo {
  Future<Either<Failure, HomeModel>> getHomeData();

  Future<Either<Failure, BannersModel>> getBanners();
}
