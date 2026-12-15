import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/otp_model.dart';
import '../models/resend_otp_model.dart';
import '../models/verify_otp_request.dart';

abstract class OtpRepo {
  /// Activates the account with the code that was emailed to it.
  Future<Either<Failure, OtpModel>> verifyOtp(VerifyOtpRequest request);

  /// Emails a fresh activation code to [email].
  Future<Either<Failure, ResendOtpModel>> resendOtp({required String email});
}
