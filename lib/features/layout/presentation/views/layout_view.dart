import 'package:flutter/services.dart';
import 'package:by3ly/core/notifications/app_notifications.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/features/home/presentation/views/home_widgets/free_ads_welcome_dialog.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_view.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_states.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_states.dart';
import 'package:by3ly/features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_cubit.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_states.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_states.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_states.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flashy_tab_bar2/flashy_tab_bar2.dart';
import 'package:flutter/cupertino.dart';
import '../../../../main_importants.dart';

class LayoutView extends StatefulWidget {
  const LayoutView({super.key});

  @override
  LayoutViewState createState() => LayoutViewState();
}

class LayoutViewState extends State<LayoutView> {
  // Variable to track the time of the last back press
  DateTime? _lastPressed;

  /// Bumped after an ad is published so the ads tab (if open) is rebuilt
  /// and refetches "my ads".
  int _adsTabVersion = 0;

  Future<void> _openAddAd() async {
    if (!await GuestGuard.requireLogin(context)) return;
    if (!mounted) return;
    final created = await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: const AddNewAdView(),
      ),
    );
    if (created == true && mounted) {
      setState(() => _adsTabVersion++);
    }
  }

  /// Guards against showing the welcome dialog twice in one session.
  bool _freeAdsWelcomeHandled = false;

  /// Shows the one-time "you have free ads" dialog to a newly registered
  /// account once its profile is loaded. The pending flag is written at
  /// registration and cleared here, so it never appears again.
  Future<void> _maybeShowFreeAdsWelcome() async {
    if (_freeAdsWelcomeHandled || GuestGuard.isGuest) return;
    final pending = CacheHelper.getData(key: StorageKeys.pendingFreeAdsWelcome);
    if (pending is! String) return;

    final user = context.read<ProfileCubit>().profileModel?.data?.user;
    if (user == null) return;

    _freeAdsWelcomeHandled = true;
    await CacheHelper.removeData(key: StorageKeys.pendingFreeAdsWelcome);

    // Another account signed in on this device before the new one was
    // activated: that account isn't new, so don't greet it.
    final email = (user.email ?? '').trim().toLowerCase();
    if (pending.isNotEmpty && email.isNotEmpty && pending != email) return;

    final freeAds = user.adsLimit ?? 0;
    if (freeAds <= 0 || !mounted) return;
    // Ad quotas belong to the payment side: hidden while payments are off.
    if (!context.read<ProfileCubit>().paymentsEnabled) return;

    final expiresAt = DateTime.tryParse(user.monthlyFreeAds?.expiresAt ?? '');
    final publishNow = await FreeAdsWelcomeDialog.show(
      context,
      freeAdsCount: freeAds,
      expiresAt: expiresAt,
    );
    if (publishNow && mounted) _openAddAd();
  }

  @override
  void initState() {
    super.initState();
    // LayoutView is recreated after login, so refresh account data once the
    // new account is available. Guests have no token, skip every request.
    // Deferred here from MyApp so the splash/first frame is not delayed; the
    // guards avoid duplicate calls when LayoutView is rebuilt.
    if (!GuestGuard.isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final profile = context.read<ProfileCubit>();
        if (profile.profileModel == null && profile.state is ProfileInitState) {
          profile.getProfile();
        }

        final fav = context.read<FavCubit>();
        if (fav.favDataModel == null && fav.state is FavInitState) {
          fav.getFavData();
        }

        final notifications = context.read<NotificationsCubit>();
        if (notifications.notificationsModel == null &&
            notifications.state is NotificationsInitState) {
          notifications.getNotificationsData();
        }

        ChatUnreadCubit.get(context).refresh();
        SupportUnreadCubit.get(context).refresh();

        // Profile may already be loaded (fetched right after OTP).
        _maybeShowFreeAdsWelcome();
      });
    }
    // If the app was launched by tapping a notification, open the
    // notifications screen once the layout (post-splash) is on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (AppNotifications.consumePendingNavigation()) {
        Navigator.of(context).pushNamed(Routes.notificationsView);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final inactiveNavColor = isDarkMode
        ? AppColors.textSecondary
        : AppColors.mainColor;
    return BlocBuilder<LayoutCubit, LayoutStates>(
      builder: (context, state) {
        var layoutCubit = LayoutCubit.get(context);
        return BlocListener<ProfileCubit, ProfileStates>(
          listenWhen: (_, current) => current is GetProfileDataSuccessState,
          listener: (_, _) => _maybeShowFreeAdsWelcome(),
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) => _onPopInvoked(didPop),
            child: Scaffold(
              body: LayoutCubit.pageIndex == 3
                  ? KeyedSubtree(
                      key: ValueKey('ads_$_adsTabVersion'),
                      child: layoutCubit.screens[LayoutCubit.pageIndex],
                    )
                  : layoutCubit.screens[LayoutCubit.pageIndex],
              // Add-ad button floating just above the bar, over the search
              // tab (the middle one) without covering it. Hidden while the
              // keyboard is open so it doesn't sit over text fields.
              floatingActionButtonLocation: const _LoweredCenterFloat(),
              floatingActionButton: MediaQuery.viewInsetsOf(context).bottom > 0
                  ? null
                  : FloatingActionButton(
                      heroTag: 'layout_add_ad',
                      onPressed: _openAddAd,
                      backgroundColor: AppColors.mainColor,
                      shape: const CircleBorder(),
                      tooltip: context.tr(LocaleKeys.addNewAd),
                      child: const Icon(Icons.add, color: AppColors.whiteColor),
                    ),
              bottomNavigationBar: FlashyTabBar(
                selectedIndex: LayoutCubit.pageIndex,
                backgroundColor: AppColors.surface,
                items: [
                  FlashyTabBarItem(
                    activeColor: AppColors.accent,
                    inactiveColor: inactiveNavColor,
                    icon: const Icon(Icons.home_filled),
                    title: Text(context.tr(LocaleKeys.home)),
                  ),
                  FlashyTabBarItem(
                    activeColor: AppColors.accent,
                    inactiveColor: inactiveNavColor,
                    icon: BlocBuilder<ChatUnreadCubit, ChatUnreadStates>(
                      builder: (context, state) {
                        final unread = ChatUnreadCubit.get(context).count;
                        return Badge(
                          isLabelVisible: unread > 0,
                          label: Text(
                            unread > 99 ? '99+' : '$unread',
                            style: const TextStyle(fontSize: 10),
                          ),
                          backgroundColor: AppColors.redColor,
                          child: const Icon(CupertinoIcons.chat_bubble),
                        );
                      },
                    ),
                    title: Text(context.tr(LocaleKeys.chat)),
                  ),
                  FlashyTabBarItem(
                    activeColor: AppColors.accent,
                    inactiveColor: inactiveNavColor,
                    icon: const Icon(CupertinoIcons.search),
                    title: Text(context.tr(LocaleKeys.search)),
                  ),
                  FlashyTabBarItem(
                    activeColor: AppColors.accent,
                    inactiveColor: inactiveNavColor,
                    icon: const Icon(CupertinoIcons.square_list),
                    title: Text(context.tr(LocaleKeys.ads)),
                  ),
                  FlashyTabBarItem(
                    activeColor: AppColors.accent,
                    inactiveColor: inactiveNavColor,
                    icon: const Icon(CupertinoIcons.person),
                    title: Text(context.tr(LocaleKeys.account)),
                  ),
                ],
                showElevation: true,
                onItemSelected: (index) {
                  // Guests may only browse: home(0) and search(2) are open,
                  // chat(1), ads(3) and account(4) need login.
                  if (GuestGuard.isGuest &&
                      (index == 1 || index == 3 || index == 4)) {
                    GuestGuard.requireLogin(context);
                    return;
                  }
                  layoutCubit.changeBottomNav(index, context);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // Handle back press and exit the app
  void _onPopInvoked(bool didPop) {
    if (didPop) {
      return; // Exit the app if the back button was pressed a second time
    }

    DateTime now = DateTime.now();
    if (_lastPressed == null ||
        now.difference(_lastPressed!) > const Duration(seconds: 2)) {
      // First press: show a message and update the time
      _lastPressed = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr(LocaleKeys.goBackExit)),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Second press within 2 seconds: close the app
      SystemNavigator.pop(); // Close the app
    }
  }
}

/// Same as [FloatingActionButtonLocation.centerFloat] but sits closer to
/// the bottom bar ([_drop] px lower), still above the search tab icon.
class _LoweredCenterFloat extends FloatingActionButtonLocation {
  const _LoweredCenterFloat();

  static const double _drop = 30;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final offset = FloatingActionButtonLocation.centerFloat.getOffset(
      scaffoldGeometry,
    );
    return Offset(offset.dx, offset.dy + _drop);
  }
}
