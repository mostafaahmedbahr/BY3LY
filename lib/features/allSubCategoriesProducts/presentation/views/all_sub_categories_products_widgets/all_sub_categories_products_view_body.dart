import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/sub_category_products_query_cubit.dart';
import 'sub_category_products_header.dart';
import 'sub_category_products_results.dart';

/// Search box + filter button on top, products grid below.
class AllSubCategoriesProductsViewBody extends StatelessWidget {
  const AllSubCategoriesProductsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SubCategoryProductsQueryCubit(),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SubCategoryProductsHeader(),
            SizedBox(height: 12),
            Expanded(child: SubCategoryProductsResults()),
          ],
        ),
      ),
    );
  }
}
