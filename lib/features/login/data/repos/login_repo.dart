import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/login_model.dart';
import '../models/login_request.dart';

abstract class LoginRepo {
  Future<Either<Failure, LoginModel>> login(LoginRequest request);

  /// Sends a password reset email. Right = the server's message.
  Future<Either<Failure, String>> resetPassword({required String email});
}
