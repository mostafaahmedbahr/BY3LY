import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/shared_cubits/session_scoped.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/support_chat_repository.dart';

/// Global, app-wide unread counter for support (staff) replies.
///
/// Registered once in GetIt and provided at the root of the widget tree.
/// Refreshed on app start, when the app returns to the foreground and after
/// any support-chat action that changes the number of unread messages.
class SupportUnreadCubit extends Cubit<SupportUnreadStates>
    with WidgetsBindingObserver, SessionScoped<SupportUnreadStates> {
  SupportUnreadCubit(this._repository) : super(SupportUnreadInitState()) {
    WidgetsBinding.instance.addObserver(this);
    listenForLogout();
  }

  /// The badge of the previous user must not survive the logout.
  @override
  void onLoggedOut() => setCount(0);

  final SupportChatRepository _repository;

  int count = 0;
  bool _isFetching = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    if (isClosed) return;
    // Guests have no token; the endpoint would 401 and could trigger the
    // global logout flow, so keep the badge at zero instead.
    if (GuestGuard.isGuest) return setCount(0);
    if (_isFetching) return;
    _isFetching = true;
    try {
      final token = await CacheTokenManger.getUserToken();
      if (isClosed) return;
      if (token == null || token.trim().isEmpty) return setCount(0);

      final epoch = sessionEpoch;
      final result = await _repository.getUnreadCount();
      if (isClosed || sessionEndedSince(epoch)) return;
      result.fold(
        (failure) => logWarning(
          'SupportUnreadCubit refresh failed: ${failure.errMessage}',
        ),
        (data) {
          if (data.status == true) setCount(data.unreadCount ?? 0);
        },
      );
    } finally {
      _isFetching = false;
    }
  }

  void setCount(int value) {
    final safe = value < 0 ? 0 : value;
    if (safe == count) return;
    count = safe;
    emit(SupportUnreadUpdated(count));
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}

sealed class SupportUnreadStates {}

final class SupportUnreadInitState extends SupportUnreadStates {}

final class SupportUnreadUpdated extends SupportUnreadStates {
  SupportUnreadUpdated(this.count);
  final int count;
}
