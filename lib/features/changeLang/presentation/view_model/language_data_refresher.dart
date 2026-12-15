import 'dart:async';

import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../chat/presentation/view_model/chat_unread_cubit.dart';
import '../../../chooseLocation/presentation/view_model/choose_location_cubit.dart';
import '../../../fav/presentation/view_model/fav_cubit.dart';
import '../../../home/presentation/view_model/home_cubit.dart';
import '../../../notifications/presentation/view_model/notifications_cubit.dart';
import '../../../privacy/presentation/view_model/privacy_cubit.dart';
import '../../../profile/presentation/view_model/profile_cubit.dart';
import '../../../reportProduct/presentation/view_model/report_product_cubit.dart';
import '../../../search/presentation/view_model/search_cubit.dart';
import '../../../seeAllBestView/presentation/view_model/see_all_best_view_cubit.dart';

/// Re-fetches the app-wide data that the API localizes, so every screen shows
/// it in the new language. Call it once the new locale is saved.
///
/// The requests run in parallel and are not awaited. Each one is isolated:
/// a sync throw or an async failure is logged and never blocks the others.
void refreshLanguageScopedData(BuildContext context) {
  // Each job reads its cubit itself, so a missing provider only fails that job.
  final jobs = <String, FutureOr<void> Function()>{
    'HomeCubit.getHome': () => context.read<HomeCubit>().getHome(),
    'HomeCubit.getBanners': () => context.read<HomeCubit>().getBanners(),
    'SearchCubit.getAllProductsForSearch': () =>
        context.read<SearchCubit>().getAllProductsForSearch(),
    'ChooseLocationCubit.getAllCitiesAndCenters': () =>
        context.read<ChooseLocationCubit>().getAllCitiesAndCenters(),
    'ReportProductCubit.refreshLoaded': () =>
        context.read<ReportProductCubit>().refreshLoaded(),
    'SeeAllBestViewCubit.getBestViewProducts': () =>
        context.read<SeeAllBestViewCubit>().getBestViewProducts(),
    // Account-scoped data: guests would only get 401s.
    if (!GuestGuard.isGuest) ...{
      'ProfileCubit.getProfile': () =>
          context.read<ProfileCubit>().getProfile(),
      'PrivacyCubit.getSettings': () =>
          context.read<PrivacyCubit>().getSettings(),
      'FavCubit.getFavData': () => context.read<FavCubit>().getFavData(),
      'NotificationsCubit.refresh': () =>
          context.read<NotificationsCubit>().refresh(),
      'ChatUnreadCubit.refresh': () =>
          context.read<ChatUnreadCubit>().refresh(),
    },
  };
  // Runs synchronously: every read happens before the caller pops the sheet.
  jobs.forEach(_runIsolated);
}

void _runIsolated(String label, FutureOr<void> Function() job) {
  unawaited(
    Future.sync(job).catchError((Object e, StackTrace s) {
      logWarning('refreshLanguageScopedData: $label failed: $e\n$s');
    }),
  );
}
