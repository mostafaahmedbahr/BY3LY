import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/all_categories_model.dart';

abstract class AllCategoriesRepo {
  Future<Either<Failure, AllCategoriesModel>> getAllCategories();
}
