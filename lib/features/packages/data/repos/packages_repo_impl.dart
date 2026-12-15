import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../models/checkout_request.dart';
import '../models/packages_model.dart';
import '../models/payment_methods_model.dart';
import '../models/subscribe_package_model.dart';
import 'packages_repo.dart';

class PackagesRepoImpl implements PackagesRepo {
  PackagesRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, PackagesModel>> getPackages() async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.subscriptionPackages,
      );
      return right(PackagesModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, PaymentMethodsModel>> getPaymentMethods() async {
    try {
      final response = await _apiService.getData(
        endPoint: EndPoints.paymentMethods,
      );
      return right(PaymentMethodsModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, SubscribePackageModel>> checkout(
    CheckoutRequest request,
  ) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.subscriptionsCheckout,
        data: await _checkoutPayload(request),
      );
      return right(SubscribePackageModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  /// JSON for a wallet checkout; multipart with the receipt for a transfer.
  Future<Object> _checkoutPayload(CheckoutRequest request) async {
    if (!request.hasReceipt) return request.toJson();
    final receiptPath = request.receiptPath!;
    return FormData.fromMap({
      ...request.toJson(),
      'receipt': await MultipartFile.fromFile(
        receiptPath,
        filename: receiptPath.split('/').last,
      ),
    });
  }
}
