import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/banners_model.dart';
import '../../data/models/home_model.dart';
import '../../data/repos/home_repo.dart';
import 'home_states.dart';

class HomeCubit extends Cubit<HomeStates> {
  HomeCubit(this.homeRepo) : super(HomeInitState());

  static HomeCubit get(BuildContext context) =>
      BlocProvider.of<HomeCubit>(context);

  final HomeRepo homeRepo;
  HomeModel? homeModel;
  BannersModel? bannersModel;

  /// Home sections; empty until the first successful load.
  HomeDataModel? get data => homeModel?.data;

  /// Slider banners shown above the search (empty-image items dropped).
  List<BannerItem> get banners =>
      (bannersModel?.banners ?? []).where((b) => b.hasImage).toList();

  /// Loads the home sections and the banners in parallel. Used for the first
  /// load, the error retry and pull-to-refresh: the old data stays on screen
  /// while reloading, so refreshing never brings the shimmer back.
  Future<void> loadAll() => Future.wait([getHome(), getBanners()]);

  Future<void> getHome() async {
    emit(GetHomeDataLoading());
    final result = await homeRepo.getHomeData();
    result.fold(
      (failure) {
        logWarning('HomeCubit getHome failed: ${failure.errMessage}');
        emit(GetHomeDataError(failure.errMessage));
      },
      (data) {
        homeModel = data;
        emit(GetHomeDataSuccess(data));
      },
    );
  }

  Future<void> getBanners() async {
    final hadBanners = banners.isNotEmpty;
    if (!hadBanners) emit(GetBannersLoading());
    final result = await homeRepo.getBanners();
    result.fold(
      (failure) {
        logWarning('HomeCubit getBanners failed: ${failure.errMessage}');
        // Silent fail when we already show banners; full error only
        // when there is nothing to display.
        if (!hadBanners) emit(GetBannersError(failure.errMessage));
      },
      (data) {
        bannersModel = data;
        emit(GetBannersSuccess());
      },
    );
  }
}
