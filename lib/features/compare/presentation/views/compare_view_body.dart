import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/compare_cubit.dart';
import '../view_model/compare_states.dart';
import 'compare_widgets/compare_loading_list.dart';
import 'compare_widgets/comparison_table.dart';
import 'compare_widgets/empty_basket.dart';

class CompareViewBody extends StatefulWidget {
  const CompareViewBody({super.key});

  @override
  State<CompareViewBody> createState() => _CompareViewBodyState();
}

class _CompareViewBodyState extends State<CompareViewBody> {
  @override
  void initState() {
    super.initState();
    context.read<CompareCubit>().fetchComparison();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompareCubit, CompareStates>(
      builder: (context, state) {
        final cubit = context.read<CompareCubit>();
        // Loaded products stay on screen while a reload runs or fails.
        final products = cubit.products;
        if (products.isNotEmpty) return ComparisonTable(products: products);

        return switch (state) {
          CompareLoading() => const CompareLoadingList(),
          CompareLoadFailed(:final message) => CustomErrorWidget(
            error: message,
            onTap: cubit.fetchComparison,
          ),
          _ => EmptyBasket(onBrowse: () => Navigator.pop(context)),
        };
      },
    );
  }
}
