import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/all_sub_categories_model.dart';

abstract class AllSubCategoriesRepo {
  Future<Either<Failure, AllSubCategoriesModel>> getSubCategories({
    required int categoryId,
  });
}
