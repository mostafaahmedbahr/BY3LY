import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/compare_model.dart';

abstract class CompareRepos {
  /// Side-by-side data for [productIds], in the order given.
  Future<Either<Failure, List<CompareProduct>>> compareProducts({
    required List<int> productIds,
  });
}
