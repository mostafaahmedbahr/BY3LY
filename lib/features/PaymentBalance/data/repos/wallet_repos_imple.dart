import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/wallet_history_model.dart';
import '../validators/top_up_amount.dart';
import 'wallet_repos.dart';

class WalletRepoImpl implements WalletRepos {
  final ApiService? apiService;

  WalletRepoImpl(this.apiService);

  @override
  Future<Either<Failure, WalletHistoryModel>> getHistory() async {
    try {
      var response = await apiService!.getData(
        endPoint: EndPoints.walletHistory,
      );
      WalletHistoryModel result = WalletHistoryModel.fromJson(response.data);
      logWarning('WalletRepo history: ${(result.history ?? []).length} items');
      return right(result);
    } catch (e, s) {
      logWarning('WalletRepo history error: $e');
      logWarning(s.toString());
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      } else {
        return left(ServerFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, GeneralModel>> topUp({
    required String amount,
    required String paymentMethod,
    required String receiptPath,
    required String idempotencyKey,
    String? transferReference,
  }) async {
    // Last line of defence: this repo can be called from places other than the
    // cubit/UI. Never post an unvalidated amount.
    final amountError = TopUpAmount.validate(amount);
    if (amountError != null) {
      return left(ServerFailure(TopUpAmount.serverMessage(amountError)));
    }

    try {
      final formData = FormData.fromMap({
        'amount': TopUpAmount.normalize(amount),
        'payment_method': paymentMethod,
        // Sent in both places so the backend can use either the standard
        // header or a form field (see the server contract).
        'idempotency_key': idempotencyKey,
        if (transferReference != null && transferReference.trim().isNotEmpty)
          'transfer_reference': transferReference.trim(),
      });
      formData.files.add(
        MapEntry(
          'receipt',
          await MultipartFile.fromFile(
            receiptPath,
            filename: receiptPath.split('/').last,
          ),
        ),
      );
      var response = await apiService!.postData(
        endPoint: EndPoints.walletTopUp,
        data: formData,
        headers: {'Idempotency-Key': idempotencyKey},
      );
      final result = GeneralModel.fromJson(response.data);
      return right(result);
    } catch (e, s) {
      logWarning('WalletRepo topUp error: $e');
      logWarning(s.toString());
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      } else {
        return left(ServerFailure(e.toString()));
      }
    }
  }
}
