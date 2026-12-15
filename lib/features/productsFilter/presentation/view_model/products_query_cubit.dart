import 'package:by3ly/core/utils/search_filter_cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/filterable_product.dart';
import '../../data/models/products_filter.dart';
import 'products_filter_matcher.dart';

/// Screen-scoped text query of a products search box. Its state is the
/// query, emitted after a short debounce so typing a word filters only once.
class ProductsQueryCubit<T extends FilterableProduct> extends Cubit<String> {
  ProductsQueryCubit() : super('');

  final TextEditingController controller = TextEditingController();
  final SearchDebouncer _debounce = SearchDebouncer();
  final ProductsFilterMatcher<T> _matcher = ProductsFilterMatcher<T>();

  bool get hasQuery => state.trim().isNotEmpty;

  /// The products that match the current query and [filter].
  List<T> visibleProducts(List<T> source, ProductsFilter filter) =>
      _matcher.match(source, query: state, filter: filter);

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
