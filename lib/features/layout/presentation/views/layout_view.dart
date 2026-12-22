import 'package:by3ly/core/deep_links/deep_link_handler.dart';
import 'package:by3ly/core/notifications/app_notifications.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_view.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_states.dart';
import 'package:by3ly/features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/features/home/presentation/views/home_widgets/free_ads_welcome_dialog.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_states.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:page_transition/page_transition.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import '../view_model/layout_cubit.dart';
import '../view_model/layout_states.dart';
import '../view_model/layout_tab.dart';
import 'layout_widgets/layout_add_ad_button.dart';
import 'layout_widgets/layout_bottom_nav_bar.dart';
import 'layout_widgets/layout_tab_body.dart';

class LayoutView extends StatefulWidget {
  const LayoutView({super.key});

  @override
  LayoutViewState createState() => LayoutViewState();
}

class LayoutViewState extends State<LayoutView> {
  static const _exitWindow = Duration(seconds: 2);

  /// Time of the last back press, for "press back again to exit".
  DateTime? _lastBackPressed;

  /// Bumped after an ad is published so the ads tab (if open) is rebuilt
  /// and refetches "my ads".
  int _adsTabVersion = 0;

  /// Guards against showing the welcome dialog twice in one session.
  bool _freeAdsWelcomeHandled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadAccountData();
      _openPendingNotification();
      DeepLinkHandler.attachLayout();
    });
  }

  @override
  void dispose() {
    DeepLinkHandler.detachLayout();
    super.dispose();
  }

  /// LayoutView is recreated after login, so refresh account data once the
  /// new account is available. Deferred here from MyApp so the splash/first
  /// frame is not delayed; the guards avoid duplicate calls on rebuild.
  /// Guests have no token, so every request is skipped.
  void _loadAccountData() {
    if (GuestGuard.isGuest) return;

    context.read<ProfileCubit>().loadIfNeeded();

    final fav = context.read<FavCubit>();
    if (fav.favDataModel == null && fav.state is FavInitState) {
      fav.getFavData();
    }

    context.read<NotificationsCubit>().loadIfNeeded();

    context.read<ChatUnreadCubit>().refresh();
    context.read<SupportUnreadCubit>().refresh();

    // Profile may already be loaded (fetched right after OTP).
    _maybeShowFreeAdsWelcome();
  }

  /// If the app was launched by tapping a notification, open the
  /// notifications screen once the layout (post-splash) is on screen.
  void _openPendingNotification() {
    if (AppNotifications.consumePendingNavigation()) {
      Navigator.of(context).pushNamed(Routes.notificationsView);
    }
  }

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

  /// Shows the one-time "you have free ads" dialog to a newly registered
  /// account once its profile is loaded. The pending flag is written at
  /// registration and cleared here, so it never appears again.
  Future<void> _maybeShowFreeAdsWelcome() async {
    if (_freeAdsWelcomeHandled || GuestGuard.isGuest) return;
    final pending = CacheHelper.getData(key: StorageKeys.pendingFreeAdsWelcome);
    if (pending is! String) return;

    final profileCubit = context.read<ProfileCubit>();
    final user = profileCubit.user;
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
    if (!profileCubit.paymentsEnabled) return;

    final publishNow = await FreeAdsWelcomeDialog.show(
      context,
      freeAdsCount: freeAds,
      expiresAt: DateTime.tryParse(user.monthlyFreeAds?.expiresAt ?? ''),
    );
    if (publishNow && mounted) _openAddAd();
  }

  void _onTabSelected(int index) {
    if (GuestGuard.isGuest && LayoutTab.requiresLogin(index)) {
      GuestGuard.requireLogin(context);
      return;
    }
    context.read<LayoutCubit>().changeBottomNav(index);
  }

  /// First back press shows a hint; a second one within [_exitWindow]
  /// closes the app.
  void _onPopInvoked(bool didPop) {
    if (didPop) return;

    final now = DateTime.now();
    final last = _lastBackPressed;
    if (last != null && now.difference(last) <= _exitWindow) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressed = now;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr(LocaleKeys.goBackExit)),
        duration: _exitWindow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return BlocListener<ProfileCubit, ProfileStates>(
      listenWhen: (_, current) => current is ProfileLoadedState,
      listener: (_, _) => _maybeShowFreeAdsWelcome(),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) => _onPopInvoked(didPop),
        child: BlocBuilder<LayoutCubit, LayoutStates>(
          builder: (context, _) {
            final index = LayoutCubit.pageIndex;
            return Scaffold(
              body: LayoutTabBody(index: index, adsTabVersion: _adsTabVersion),
              floatingActionButtonLocation: const LoweredCenterFloat(),
              // Hidden while the keyboard is open so it doesn't sit over
              // text fields.
              floatingActionButton: keyboardOpen
                  ? null
                  : LayoutAddAdButton(onPressed: _openAddAd),
              bottomNavigationBar: LayoutBottomNavBar(
                selectedIndex: index,
                onItemSelected: _onTabSelected,
              ),
            );
          },
        ),
      ),
    );
  }
}
