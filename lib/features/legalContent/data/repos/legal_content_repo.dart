import 'package:by3ly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

import '../models/legal_content_model.dart';

abstract class LegalContentRepo {
  Future<Either<Failure, LegalContentModel>> getLegalContent(
    LegalContentType type,
  );
}
