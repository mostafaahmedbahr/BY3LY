import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/logout_model.dart';
import '../models/profile_data_model.dart';

abstract class ProfileRepos {
  Future<Either<Failure, ProfileModel>> getProfileData();

  /// Revokes the current token on the server.
  Future<Either<Failure, LogoutModel>> logout();
}
