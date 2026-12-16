import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_cubit.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'core/shared_cubits/auth_cubit/auth_cubit.dart';
import 'features/chooseLocation/data/repos/choose_location_repos.dart';
import 'features/forceUpdate/presentation/views/force_update_widgets/force_update_resume_barrier.dart';
import 'features/screenshotFeedback/presentation/views/screenshot_feedback_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'features/changeLang/presentation/view_model/change_lang_cubit.dart';
import 'features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'features/layout/presentation/view_model/layout_cubit.dart';
import 'features/reportProduct/presentation/view_model/report_product_cubit.dart';
import 'features/seeAllBestView/presentation/view_model/see_all_best_view_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'features/helpSupportChat/presentation/view_model/help_support_chat_cubit.dart';
import 'features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/features/home/presentation/view_model/home_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/search/presentation/view_model/search_cubit.dart';
import 'package:by3ly/features/home/data/repos/home_repo.dart';
import 'package:by3ly/features/seeAllBestView/data/repos/see_all_best_view_repo.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos.dart';
import 'package:by3ly/features/fav/data/repos/fav_repos.dart';
import 'package:by3ly/features/search/data/repos/search_repos.dart';
import 'package:by3ly/features/notifications/data/repos/notifications_repo.dart';
import 'package:by3ly/features/reportProduct/data/report_product_repos/report_product_repos.dart';
import 'package:by3ly/features/compare/data/repos/compare_repos.dart';
import 'package:by3ly/features/helpSupportChat/data/repos/support_chat_repository.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // Providers only — no page/network work here. Account-wide fetches run
      // once LayoutView is on screen; screen-specific fetches run on open.
      providers: [
        BlocProvider(create: (context) => AuthCubit()..checkAuthStatus()),
        BlocProvider(create: (context) => LayoutCubit()),
        BlocProvider(
          create: (context) => ProfileCubit(getIt.get<ProfileRepos>()),
        ),
        BlocProvider(
          create: (context) =>
              ReportProductCubit(getIt.get<ReportProductsRepos>()),
        ),
        BlocProvider(
          create: (context) => HelpSupportChatCubit(
            getIt.get<SupportChatRepository>(),
            getIt.get<SupportUnreadCubit>(),
          ),
        ),
        BlocProvider(create: (context) => FavCubit(getIt.get<FavRepos>())),
        BlocProvider(
          create: (context) => SearchCubit(getIt.get<SearchRepos>()),
        ),
        BlocProvider(
          // Loaded once at startup: shared by add-ad and products filter.
          lazy: false,
          create: (context) =>
              ChooseLocationCubit(getIt.get<ChooseLocationRepos>())
                ..loadCities(),
        ),
        BlocProvider(create: (context) => LanguageCubit()),
        BlocProvider(
          create: (context) =>
              SeeAllBestViewCubit(getIt.get<SeeAllBestViewRepo>()),
        ),
        BlocProvider(create: (context) => HomeCubit(getIt.get<HomeRepo>())),
        BlocProvider(
          create: (context) => CompareCubit(getIt.get<CompareRepos>()),
        ),
        BlocProvider(
          create: (context) =>
              NotificationsCubit(getIt.get<NotificationsRepo>()),
        ),
        // Shared singletons: badges are refreshed from LayoutView once the
        // first frame is on screen, and after chat actions/lifecycle resumes.
        BlocProvider<ChatUnreadCubit>.value(
          value: getIt.get<ChatUnreadCubit>(),
        ),
        BlocProvider<SupportUnreadCubit>.value(
          value: getIt.get<SupportUnreadCubit>(),
        ),
      ],
      child: ThemeProvider(
        initTheme: AppThemes.initial,
        duration: const Duration(milliseconds: 500),
        builder: (_, theme) {
          return ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, child) {
              return MaterialApp(
                home: child,
                onGenerateRoute: getIt<AppRouter>().generateRoute,
                initialRoute: Routes.splashView,
                navigatorKey: getIt<AppRouter>().navigatorKey,
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                debugShowCheckedModeBanner: false,
                title: "BY3LY",
                theme: theme,
                // Colors come from the theme's AppPalette extension, so a
                // theme switch rebuilds exactly the widgets that read them.
                builder: (context, child) => ThemeSwitchingArea(
                  // Blocks touches while the version is re-checked after
                  // the app returns from the background.
                  child: ForceUpdateResumeBarrier(
                    // Shows report/suggestion sheet after a screenshot.
                    child: ScreenshotFeedbackScope(child: child!),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
