import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/search_cubit.dart';
import '../../view_model/search_query_cubit.dart';
import 'search_header.dart';
import 'search_results.dart';

/// Search box + filter button on top, results below.
class SearchViewBody extends StatelessWidget {
  const SearchViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (context) {
        // Loaded on demand the first time the screen opens; the list is
        // kept in the app-wide SearchCubit, so reopening does not refetch.
        context.read<SearchCubit>().loadIfNeeded();
        return SearchQueryCubit();
      },
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SearchHeader(),
            CustomSizedBox(height: 12),
            Expanded(child: SearchResults()),
          ],
        ),
      ),
    );
  }
}
