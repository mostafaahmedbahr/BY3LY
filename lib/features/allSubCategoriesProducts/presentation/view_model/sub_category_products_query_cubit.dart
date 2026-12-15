import 'package:by3ly/features/productsFilter/presentation/view_model/products_query_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/all_sub_categories_products_model.dart';

/// Screen-scoped text query of the sub-category products search box.
class SubCategoryProductsQueryCubit
    extends ProductsQueryCubit<SubCategoryProduct> {
  static SubCategoryProductsQueryCubit get(BuildContext context) =>
      BlocProvider.of<SubCategoryProductsQueryCubit>(context);
}
