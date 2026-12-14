import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/seeAllBestView/data/models/see_all_best_view_model.dart';
import 'package:by3ly/features/seeAllBestView/data/repos/see_all_best_view_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'see_all_best_view_states.dart';

class SeeAllBestViewCubit extends Cubit<SeeAllBestViewStates> {
  SeeAllBestViewCubit(this.repo) : super(SeeAllBestViewInitialState());

  static SeeAllBestViewCubit get(BuildContext context) =>
      BlocProvider.of<SeeAllBestViewCubit>(context);

  final SeeAllBestViewRepo repo;

  /// Products of every page loaded so far, without duplicates.
  List<Products> products = const [];
  bool hasLoaded = false;

  int currentPage = 1;
  int lastPage = 1;
  bool isLoadingMore = false;
  bool get hasMore => currentPage < lastPage;

  /// Loads page 1, replacing whatever is on screen.
  Future<void> getBestViewProducts() async {
    currentPage = 1;
    lastPage = 1;
    emit(SeeAllBestViewLoadingState());

    final result = await repo.getBestViewProducts(page: 1);
    result.fold(
      (failure) => _fail(failure.errMessage, loadMore: false),
      (model) {
        if (model.status != true) {
          return _fail(model.message, loadMore: false);
        }
        products = model.data?.products ?? const [];
        hasLoaded = true;
        _readPagination(model, requestedPage: 1);
        emit(SeeAllBestViewSuccessState());
      },
    );
  }

  /// Appends the next page. Ignored while a page is loading or on the last one.
  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    emit(SeeAllBestViewPaginatingState());

    final page = currentPage + 1;
    final result = await repo.getBestViewProducts(page: page);
    isLoadingMore = false;
    result.fold(
      (failure) => _fail(failure.errMessage, loadMore: true),
      (model) {
        if (model.status != true) {
          return _fail(model.message, loadMore: true);
        }
        final seen = products.map((p) => p.id).toSet();
        final fresh = (model.data?.products ?? const <Products>[]).where(
          (p) => seen.add(p.id),
        );
        products = [...products, ...fresh];
        _readPagination(model, requestedPage: page);
        emit(SeeAllBestViewSuccessState());
      },
    );
  }

  void _readPagination(SeeAllBestViewModel model, {required int requestedPage}) {
    final pagination = model.data?.pagination;
    currentPage = pagination?.currentPage ?? requestedPage;
    lastPage = pagination?.totalPages ?? currentPage;
  }

  void _fail(String? message, {required bool loadMore}) {
    final error = message ?? 'Something went wrong';
    logWarning('SeeAllBestViewCubit failed: $error');
    emit(
      loadMore
          ? SeeAllBestViewPaginationErrorState(error)
          : SeeAllBestViewErrorState(error),
    );
  }
}
