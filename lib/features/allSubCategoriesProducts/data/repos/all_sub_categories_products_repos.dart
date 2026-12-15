import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:dartz/dartz.dart';

import '../models/all_sub_categories_products_model.dart';

abstract class AllSubCategoriesProductsRepos {
  /// One page of a sub-category's products, narrowed server-side by
  /// [filter] (same keys as the search screen).
  Future<Either<Failure, AllSubCategoriesProductsModel>>
  getAllSubCategoriesProductsData({
    required int subCategoryId,
    int page = 1,
    int perPage = 10,
    ProductsFilter filter = const ProductsFilter.empty(),
  });
}
