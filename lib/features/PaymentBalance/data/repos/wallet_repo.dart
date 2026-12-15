import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/top_up_request.dart';
import '../models/wallet_history_model.dart';

abstract class WalletRepo {
  /// The user's wallet movements, newest first.
  Future<Either<Failure, WalletHistoryModel>> getHistory();

  /// Submits a transfer top-up for review. The balance only changes once
  /// the server approves the receipt.
  Future<Either<Failure, GeneralModel>> topUp(TopUpRequest request);
}
