import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import '../models/all_products_search_model.dart';

abstract class SearchRepos {
  Future<Either<Failure, AllProductsSearchModel>> getAllProductsForSearch({
    int page = 1,
    ProductsFilter? filter,
  });
}
