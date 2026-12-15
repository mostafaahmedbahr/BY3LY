import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/top_up_request.dart';
import '../models/wallet_history_model.dart';
import '../validators/top_up_amount.dart';
import 'wallet_repo.dart';

class WalletRepoImpl implements WalletRepo {
  WalletRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, WalletHistoryModel>> getHistory() async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.walletHistory,
      );
      return right(WalletHistoryModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, GeneralModel>> topUp(TopUpRequest request) async {
    // Last line of defence: this repo can be called from places other than
    // the cubit. Never post an unvalidated amount.
    final amountError = TopUpAmount.validate(request.amount);
    if (amountError != null) {
      return left(ServerFailure(TopUpAmount.serverMessage(amountError)));
    }

    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.walletTopUp,
        data: await _topUpPayload(request),
        headers: {'Idempotency-Key': request.idempotencyKey},
      );
      return right(GeneralModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  /// Multipart: the form fields plus the receipt image.
  Future<FormData> _topUpPayload(TopUpRequest request) async {
    return FormData.fromMap({
      ...request.toFields(),
      'amount': TopUpAmount.normalize(request.amount),
      'receipt': await MultipartFile.fromFile(
        request.receiptPath,
        filename: request.receiptPath.split('/').last,
      ),
    });
  }
}
