import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';

import '../../data/models/wanted_model.dart';

enum WantedStatus { loading, success, failure }

/// Single immutable state of a wanted list (everyone's or the user's own).
class WantedState {
  const WantedState({
    this.status = WantedStatus.loading,
    this.items = const [],
    this.page = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.error,
    this.filter = const ProductsFilter.empty(),
  });

  final WantedStatus status;

  /// Requests of every page loaded so far.
  final List<WantedModel> items;
  final int page;
  final int lastPage;
  final bool isLoadingMore;

  /// Page-1 error when [status] is failure, otherwise a "load more" error.
  final String? error;
  final ProductsFilter filter;

  bool get hasMore => page < lastPage;

  WantedState copyWith({
    WantedStatus? status,
    List<WantedModel>? items,
    int? page,
    int? lastPage,
    bool? isLoadingMore,
    String? error,
    ProductsFilter? filter,
  }) => WantedState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    lastPage: lastPage ?? this.lastPage,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    // Errors are cleared unless the new state sets one.
    error: error,
    filter: filter ?? this.filter,
  );

  @override
  String toString() =>
      'WantedState($status, items: ${items.length}, page: $page/$lastPage, '
      'isLoadingMore: $isLoadingMore, error: $error)';
}
