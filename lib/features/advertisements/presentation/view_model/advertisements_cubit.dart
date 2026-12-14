import 'dart:collection';

import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/my_ads_data_model.dart';
import '../../data/repos/advertisements_repos.dart';
import 'ads_tab.dart';
import 'advertisements_states.dart';

/// The seller's own ads: paginated list, tab/search filtering, and the
/// delete / pause / resume actions.
class AdvertisementsCubit extends Cubit<AdvertisementsStates> {
  AdvertisementsCubit(this._repo) : super(AdvertisementsInitState());

  static AdvertisementsCubit get(BuildContext context) =>
      BlocProvider.of<AdvertisementsCubit>(context);

  final AdvertisementsRepo _repo;

  static const String _fallbackError = 'Something went wrong';

  // ------------------------------------------------------------- list ---

  /// Page size sent to the backend, and used for the local fallback when
  /// the response carries no pagination info.
  static const int adsPerPage = 10;

  List<Ads> _ads = [];
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoadingMore = false;

  /// Bumped on every refresh so a late "load more" response from before the
  /// refresh is dropped instead of being appended to the new list.
  int _generation = 0;

  /// Every loaded ad, regardless of the selected tab or search query.
  UnmodifiableListView<Ads> get ads => UnmodifiableListView(_ads);
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _currentPage < _lastPage;

  /// Loads the seller's ads.
  ///
  /// `loadMore: false` (pull-to-refresh, refresh after an edit) resets to
  /// page 1 and replaces the list; `loadMore: true` appends the next page.
  Future<void> fetchMyAds({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoadingMore || !hasMore) return;
      _isLoadingMore = true;
      emit(MyAdsLoadingMoreState());
    } else {
      _generation++;
      _isLoadingMore = false;
      _currentPage = 1;
      _lastPage = 1;
      _ads = [];
      emit(MyAdsLoadingState());
    }

    final generation = _generation;
    final page = loadMore ? _currentPage + 1 : 1;
    final result = await _repo.getMyAdsData(page: page, perPage: adsPerPage);
    if (isClosed || generation != _generation) return;
    _isLoadingMore = false;

    final (response, error) = result.fold<(MyAdsDataModel?, String?)>(
      (failure) => (null, failure.errMessage),
      (data) => data.status == true
          ? (data, null)
          : (null, data.message ?? _fallbackError),
    );
    if (response == null) {
      final message = error ?? _fallbackError;
      logWarning('AdvertisementsCubit fetchMyAds page=$page failed: $message');
      emit(
        loadMore ? MyAdsLoadMoreErrorState(message) : MyAdsErrorState(message),
      );
      return;
    }

    final pageAds = _applyPage(response.data, page);
    _ads = loadMore ? [..._ads, ...pageAds] : pageAds;
    logSuccess('AdvertisementsCubit page=$page/$_lastPage ads=${_ads.length}');
    emit(MyAdsSuccessState());
  }

  /// Updates the page counters from [data] and returns the ads of [page].
  List<Ads> _applyPage(MyAdsData? data, int page) {
    final rawAds = data?.ads ?? const <Ads>[];
    final pagination = data?.pagination;
    if (pagination != null) {
      // Server-side pagination: trust its numbers and keep every item.
      _currentPage = pagination.currentPage ?? page;
      _lastPage = _atLeastOne(pagination.resolvedLastPage ?? page);
      return [...rawAds];
    }
    // The backend ignored `page` and sent everything: paginate locally so
    // the list still grows page by page.
    _currentPage = page;
    _lastPage = _atLeastOne((rawAds.length / adsPerPage).ceil());
    return rawAds.skip((page - 1) * adsPerPage).take(adsPerPage).toList();
  }

  static int _atLeastOne(int value) => value < 1 ? 1 : value;

  // ---------------------------------------------------------- filters ---

  AdsTab _selectedTab = AdsTab.all;
  String _searchQuery = '';

  AdsTab get selectedTab => _selectedTab;
  String get searchQuery => _searchQuery;
  bool get hasSearch => _searchQuery.trim().isNotEmpty;

  void selectTab(AdsTab tab) {
    if (tab == _selectedTab) return;
    _selectedTab = tab;
    emit(AdsFilterChangedState());
  }

  void search(String query) {
    _searchQuery = query;
    emit(AdsFilterChangedState());
  }

  int countFor(AdsTab tab) => _ads.where(tab.includes).length;

  /// Ads of the selected tab that match the search query (name or desc).
  List<Ads> get visibleAds {
    final query = _searchQuery.trim().toLowerCase();
    return [
      for (final ad in _ads)
        if (_selectedTab.includes(ad) &&
            (query.isEmpty || ad.matchesQuery(query)))
          ad,
    ];
  }

  // ---------------------------------------------------------- actions ---

  /// Ads with a request in flight; blocks double taps and lets each card
  /// show its own spinner.
  final Set<int> _deleting = {};
  final Set<int> _togglingPause = {};

  bool isDeleting(int? adId) => _deleting.contains(adId);
  bool isTogglingPause(int? adId) => _togglingPause.contains(adId);
  bool isBusy(int? adId) => isDeleting(adId) || isTogglingPause(adId);

  Future<void> deleteAd({required int adId}) async {
    if (!_deleting.add(adId)) return;
    emit(DeleteAdLoadingState(adId));

    final result = await _repo.deleteAd(adId: adId);
    _deleting.remove(adId);
    if (isClosed) return;

    result.fold((failure) => _emitDeleteError(adId, failure.errMessage), (
      data,
    ) {
      if (data.status != true) {
        return _emitDeleteError(adId, data.message ?? _fallbackError);
      }
      _ads = [..._ads]..removeWhere((ad) => ad.id == adId);
      emit(DeleteAdSuccessState(adId, data.message));
      AdsChanges.notify();
    });
  }

  void _emitDeleteError(int adId, String error) {
    logWarning('AdvertisementsCubit deleteAd($adId) failed: $error');
    emit(DeleteAdErrorState(adId, error));
  }

  /// Pauses the ad so it is no longer visible to others.
  Future<void> pauseAd({required int adId}) =>
      _setPaused(adId: adId, pause: true);

  /// Resumes a paused ad so it is visible to others again.
  Future<void> resumeAd({required int adId}) =>
      _setPaused(adId: adId, pause: false);

  Future<void> _setPaused({required int adId, required bool pause}) async {
    if (!_togglingPause.add(adId)) return;
    emit(PauseResumeAdLoadingState(adId, pause: pause));

    final result = pause
        ? await _repo.pauseAd(adId: adId)
        : await _repo.resumeAd(adId: adId);
    _togglingPause.remove(adId);
    if (isClosed) return;

    result.fold((failure) => _emitPauseError(adId, failure.errMessage), (data) {
      if (data.status != true) {
        return _emitPauseError(adId, data.message ?? _fallbackError);
      }
      // Trust the backend; fall back to the requested action when the
      // payload omits `is_paused`.
      final isPaused = data.data?.isPaused ?? pause;
      for (final ad in _ads) {
        if (ad.id == adId) ad.isPaused = isPaused;
      }
      emit(PauseResumeAdSuccessState(adId, isPaused, data.message));
      AdsChanges.notify();
    });
  }

  void _emitPauseError(int adId, String error) {
    logWarning('AdvertisementsCubit pause/resume($adId) failed: $error');
    emit(PauseResumeAdErrorState(adId, error));
  }
}
