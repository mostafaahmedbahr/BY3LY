import 'package:by3ly/features/productsFilter/presentation/view_model/products_query_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/all_products_search_model.dart';

/// Screen-scoped text query of the search box.
class SearchQueryCubit extends ProductsQueryCubit<Products> {
  static SearchQueryCubit get(BuildContext context) =>
      BlocProvider.of<SearchQueryCubit>(context);
}
