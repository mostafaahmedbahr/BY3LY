import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/products_query_field.dart';
import 'package:flutter/material.dart';

import '../../view_model/search_query_cubit.dart';

class SearchTextField extends StatelessWidget {
  const SearchTextField({super.key});

  @override
  Widget build(BuildContext context) =>
      const ProductsQueryField<SearchQueryCubit>();
}
