import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/general_models/general_model.dart';
import '../models/wanted_model.dart';
import '../models/wanted_request.dart';

/// "ناقصني": free requests for things customers could not find.
abstract class WantedRepo {
  /// Everyone's visible requests, newest first.
  Future<Either<Failure, WantedListModel>> getWanted({
    int page = 1,
    String search = '',
    ProductsFilter filter = const ProductsFilter.empty(),
  });

  /// The signed-in user's requests, paused ones included.
  Future<Either<Failure, WantedListModel>> getMyWanted({int page = 1});

  Future<Either<Failure, WantedDetailsModel>> getWantedDetails({
    required int wantedId,
  });

  Future<Either<Failure, GeneralModel>> addWanted(WantedRequest request);

  Future<Either<Failure, GeneralModel>> deleteWanted({required int wantedId});
}
