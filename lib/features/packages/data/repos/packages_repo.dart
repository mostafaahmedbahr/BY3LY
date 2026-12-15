import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/checkout_request.dart';
import '../models/packages_model.dart';
import '../models/payment_methods_model.dart';
import '../models/subscribe_package_model.dart';

abstract class PackagesRepo {
  /// The subscription packages, each flagged with the user's own
  /// subscription state.
  Future<Either<Failure, PackagesModel>> getPackages();

  /// The transfer methods (Vodafone Cash, InstaPay, ...) with their accounts.
  Future<Either<Failure, PaymentMethodsModel>> getPaymentMethods();

  /// Subscribes to a package, from the wallet or with a transfer receipt.
  Future<Either<Failure, SubscribePackageModel>> checkout(
    CheckoutRequest request,
  );
}
