import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

import '../models/how_to_make_purchase_model.dart';

abstract class HowToMakePurchaseRepo {
  Future<Either<Failure, HowToMakePurchaseModel>> getInstructions();
}
