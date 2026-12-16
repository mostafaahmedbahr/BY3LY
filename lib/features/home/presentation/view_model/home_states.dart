import '../../data/models/banners_model.dart';
import '../../data/models/home_model.dart';

enum HomeStatus { initial, loading, success, failure }

/// Single immutable state for the home screen. Every field the UI reads lives
/// here, so widgets never reach into the cubit for data and `buildWhen` can
/// compare the previous and current values directly.
class HomeState {
  const HomeState({
    this.homeStatus = HomeStatus.initial,
    this.homeModel,
    this.homeError,
    this.bannersStatus = HomeStatus.initial,
    this.banners = const [],
    this.bannersError,
  });

  final HomeStatus homeStatus;
  final HomeModel? homeModel;
  final String? homeError;

  final HomeStatus bannersStatus;

  /// Slider banners shown above the search (empty-image items dropped).
  final List<BannerItem> banners;
  final String? bannersError;

  /// Home sections; null until the first successful load.
  HomeDataModel? get data => homeModel?.data;

  bool get isInitial =>
      homeStatus == HomeStatus.initial && bannersStatus == HomeStatus.initial;

  HomeState copyWith({
    HomeStatus? homeStatus,
    HomeModel? homeModel,
    String? homeError,
    HomeStatus? bannersStatus,
    List<BannerItem>? banners,
    String? bannersError,
  }) {
    return HomeState(
      homeStatus: homeStatus ?? this.homeStatus,
      homeModel: homeModel ?? this.homeModel,
      // Errors are cleared unless the new state sets one.
      homeError: homeError,
      bannersStatus: bannersStatus ?? this.bannersStatus,
      banners: banners ?? this.banners,
      bannersError: bannersError,
    );
  }

  @override
  String toString() =>
      'HomeState(home: $homeStatus, banners: $bannersStatus '
      '(${banners.length}), homeError: $homeError, bannersError: $bannersError)';
}
