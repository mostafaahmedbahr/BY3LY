import 'package:by3ly/core/utils/search_filter_cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../allSubCategoriesProducts/presentation/views/all_sub_categories_products_widgets/products_filter.dart';
import '../../data/models/all_products_search_model.dart';
import 'search_products_matcher.dart';

/// Screen-scoped text query of the search box. Its state is the query,
/// emitted after a short debounce so typing a word filters only once.
class SearchQueryCubit extends Cubit<String> {
  SearchQueryCubit() : super('');

  static SearchQueryCubit get(BuildContext context) =>
      BlocProvider.of<SearchQueryCubit>(context);

  final TextEditingController controller = TextEditingController();
  final SearchDebouncer _debounce = SearchDebouncer();

  final SearchProductsMatcher _matcher = SearchProductsMatcher();

  bool get hasQuery => state.trim().isNotEmpty;

  /// The products that match the current query and [filter].
  List<Products> visibleProducts(
    List<Products> source,
    ProductsFilter filter,
  ) => _matcher.match(source, query: state, filter: filter);

  void onChanged(String text) => _debounce(() => emit(text));

  /// Empties the box and shows the unfiltered list right away.
  void clear() {
    _debounce.cancel();
    controller.clear();
    emit('');
  }

  @override
  Future<void> close() {
    _debounce.dispose();
    controller.dispose();
    return super.close();
  }
}
