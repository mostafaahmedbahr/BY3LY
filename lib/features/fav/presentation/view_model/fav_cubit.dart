import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/core/shared_cubits/session_scoped.dart';
import 'package:by3ly/features/fav/data/models/fav_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/fav_repos.dart';
import 'fav_states.dart';

class FavCubit extends Cubit<FavStates> with SessionScoped<FavStates> {
  FavCubit(this._repo) : super(FavInitState()) {
    listenForLogout();
  }

  static String get _fallbackError => LocaleKeys.errorUnexpected.tr();

  final FavRepos _repo;

  /// The last list the server returned; null until the first success.
  FavDataModel? favDataModel;

  /// Source of truth for hearts across the whole app.
  /// Synced from [getFavData] and updated optimistically by [toggleFavourite].
  final Set<int> favouriteIds = {};

  bool isFavourite(int? productId) =>
      productId != null && favouriteIds.contains(productId);

  Future<void> getFavData() async {
    final epoch = sessionEpoch;
    emit(GetFavDataLoading());
    final result = await _repo.getFavData();
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold(
      (failure) {
        logWarning('FavCubit getFavData failed: ${failure.errMessage}');
        emit(GetFavDataError(failure.errMessage));
      },
      (data) {
        if (data.status != true) {
          emit(GetFavDataError(data.serverMessage ?? _fallbackError));
          return;
        }
        favDataModel = data;
        favouriteIds
          ..clear()
          ..addAll([
            for (final f in data.data?.favourites ?? const <Favourites>[])
              if (f.id != null) f.id!,
          ]);
        emit(GetFavDataSuccess(data));
      },
    );
  }

  Future<void> addProductToFav({required int productId}) async {
    final epoch = sessionEpoch;
    emit(AddProductToFavLoading());
    final result = await _repo.addProductToFav(productId: productId);
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold(
      (failure) {
        logWarning('FavCubit addProductToFav failed: ${failure.errMessage}');
        emit(AddProductToFavError(failure.errMessage));
      },
      (data) {
        if (data.status != true) {
          emit(AddProductToFavError(data.message ?? _fallbackError));
          return;
        }
        favouriteIds.add(productId);
        emit(AddProductToFavSuccess(data));
        getFavData();
      },
    );
  }

  Future<void> removeProductFromFav({required int productId}) async {
    final epoch = sessionEpoch;
    emit(RemoveProductFromFavLoading());
    final result = await _repo.removeProductFromFav(productId: productId);
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold(
      (failure) {
        logWarning(
          'FavCubit removeProductFromFav failed: ${failure.errMessage}',
        );
        emit(RemoveProductFromFavError(failure.errMessage));
      },
      (data) {
        if (data.status != true) {
          emit(RemoveProductFromFavError(data.message ?? _fallbackError));
          return;
        }
        _dropLocally(productId);
        emit(RemoveProductFromFavSuccess(data));
        // Refresh so ids stay in sync with the server.
        getFavData();
      },
    );
  }

  /// Toggle from anywhere (home cards, details, search...).
  /// Emits an optimistic state first so hearts update instantly,
  /// reverts on failure.
  Future<void> toggleFavourite({required int productId}) async {
    final epoch = sessionEpoch;
    final wasFav = favouriteIds.contains(productId);
    _setFavourite(productId, !wasFav);
    emit(FavToggleOptimistic(productId, !wasFav));

    final Either<Failure, GeneralModel> result = wasFav
        ? await _repo.removeProductFromFav(productId: productId)
        : await _repo.addProductToFav(productId: productId);
    if (isClosed || sessionEndedSince(epoch)) return;

    result.fold(
      (failure) {
        logWarning('FavCubit toggleFavourite failed: ${failure.errMessage}');
        _setFavourite(productId, wasFav);
        emit(FavToggleError(failure.errMessage));
      },
      (data) {
        if (data.status != true) {
          _setFavourite(productId, wasFav);
          emit(FavToggleError(data.message ?? _fallbackError));
          return;
        }
        if (wasFav) _dropLocally(productId);
        emit(FavToggleSuccess(productId, !wasFav, data.message));
        getFavData();
      },
    );
  }

  @override
  void onLoggedOut() {
    favDataModel = null;
    favouriteIds.clear();
    emit(FavInitState());
  }

  void _setFavourite(int productId, bool isFav) =>
      isFav ? favouriteIds.add(productId) : favouriteIds.remove(productId);

  /// Removes a product from the cached list and the id set, so the
  /// favourites screen drops it before the refresh comes back.
  void _dropLocally(int productId) {
    favouriteIds.remove(productId);
    favDataModel?.data?.favourites?.removeWhere((f) => f.id == productId);
  }
}
