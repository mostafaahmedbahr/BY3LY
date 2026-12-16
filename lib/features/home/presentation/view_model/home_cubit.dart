import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/home_repo.dart';
import 'home_states.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this.homeRepo) : super(const HomeState());

  final HomeRepo homeRepo;

  /// Loads the home sections and the banners in parallel. Used for the first
  /// load, the error retry and pull-to-refresh: the old data stays in the
  /// state while reloading, so refreshing never brings the shimmer back.
  Future<void> loadAll() => Future.wait([getHome(), getBanners()]);

  Future<void> getHome() async {
    emit(state.copyWith(homeStatus: HomeStatus.loading));
    final result = await homeRepo.getHomeData();
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('HomeCubit getHome failed: ${failure.errMessage}');
        emit(
          state.copyWith(
            homeStatus: HomeStatus.failure,
            homeError: failure.errMessage,
          ),
        );
      },
      (data) =>
          emit(state.copyWith(homeStatus: HomeStatus.success, homeModel: data)),
    );
  }

  Future<void> getBanners() async {
    final hadBanners = state.banners.isNotEmpty;
    if (!hadBanners) emit(state.copyWith(bannersStatus: HomeStatus.loading));
    final result = await homeRepo.getBanners();
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('HomeCubit getBanners failed: ${failure.errMessage}');
        // Silent fail when we already show banners; full error only
        // when there is nothing to display.
        if (!hadBanners) {
          emit(
            state.copyWith(
              bannersStatus: HomeStatus.failure,
              bannersError: failure.errMessage,
            ),
          );
        }
      },
      (data) => emit(
        state.copyWith(
          bannersStatus: HomeStatus.success,
          banners: (data.banners ?? []).where((b) => b.hasImage).toList(),
        ),
      ),
    );
  }
}
