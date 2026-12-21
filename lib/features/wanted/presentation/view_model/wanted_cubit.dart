import 'dart:async';

import 'package:by3ly/core/app_services/local_services/wanted_changes.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/wanted_repo.dart';
import 'wanted_states.dart';

/// Paged wanted requests: everyone's with search and filters, or only the
/// signed-in user's when [mine] is true. Reloads when a request is published
/// or deleted anywhere in the app.
class WantedCubit extends Cubit<WantedState> {
  WantedCubit(this._repo, {this.mine = false}) : super(const WantedState()) {
    _changesSub = WantedChanges.stream.listen((_) => fetch());
  }

  static const Duration _searchDelay = Duration(milliseconds: 400);

  final WantedRepo _repo;
  final bool mine;
  late final StreamSubscription<void> _changesSub;
  Timer? _searchTimer;
  String _search = '';

  /// Bumped by every page-1 load, so late responses of an older load are
  /// dropped instead of mixing lists.
  int _generation = 0;

  /// Loads page 1, replacing the list.
  Future<void> fetch() {
    _generation++;
    emit(WantedState(filter: state.filter));
    return _loadPage(1);
  }

  /// Appends the next page. Ignored while a page loads or on the last one.
  Future<void> loadMore() async {
    if (state.status != WantedStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    await _loadPage(state.page + 1);
  }

  /// Searches once the user stops typing.
  void search(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () {
      if (query.trim() == _search) return;
      _search = query.trim();
      fetch();
    });
  }

  void applyFilter(ProductsFilter filter) {
    emit(state.copyWith(filter: filter));
    fetch();
  }

  Future<void> _loadPage(int page) async {
    final generation = _generation;
    final result = mine
        ? await _repo.getMyWanted(page: page)
        : await _repo.getWanted(
            page: page,
            search: _search,
            filter: state.filter,
          );
    if (isClosed || generation != _generation) return;

    result.fold((failure) => _fail(failure.errMessage, page), (data) {
      if (data.status != true) return _fail(data.message, page);
      emit(
        state.copyWith(
          status: WantedStatus.success,
          items: [if (page > 1) ...state.items, ...data.wanted],
          page: page,
          lastPage: data.totalPages ?? page,
          isLoadingMore: false,
        ),
      );
    });
  }

  void _fail(String? message, int page) {
    final error = message ?? LocaleKeys.errorUnexpected.tr();
    logWarning('WantedCubit page=$page failed: $error');
    emit(
      state.copyWith(
        // A failed "load more" keeps the loaded requests on screen.
        status: page == 1 ? WantedStatus.failure : null,
        isLoadingMore: false,
        error: error,
      ),
    );
  }

  @override
  Future<void> close() {
    _searchTimer?.cancel();
    unawaited(_changesSub.cancel());
    return super.close();
  }
}
