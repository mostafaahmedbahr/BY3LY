import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/shared_cubits/session_scoped.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/notifications_model.dart';
import '../../data/repos/notifications_repo.dart';
import 'notifications_states.dart';

/// Client-side read-status filter applied on top of the loaded pages.
enum NotificationReadFilter { all, read, unread }

/// App-wide notifications state: the list screen and the Home unread badge.
///
/// Reads and deletes are optimistic: the list and badge update at once and
/// roll back if the server call fails.
class NotificationsCubit extends Cubit<NotificationsStates>
    with SessionScoped<NotificationsStates> {
  NotificationsCubit(this._repo) : super(NotificationsInitial()) {
    // FCM handling in AppNotifications is static and has no BuildContext,
    // so it reaches this cubit through this reference.
    activeInstance = this;
    listenForLogout();
  }

  /// The cubit instance wired into the widget tree (Home badge + list).
  static NotificationsCubit? activeInstance;

  /// Data older than this is refetched when the screen opens.
  static const _staleAfter = Duration(seconds: 30);

  static String get _fallbackError => LocaleKeys.errorUnexpected.tr();

  final NotificationsRepo _repo;

  List<AppNotification> _items = const [];

  /// Every loaded notification, newest first. Never mutate: it is replaced.
  List<AppNotification> get notifications => _items;

  NotificationReadFilter readFilter = NotificationReadFilter.all;

  /// Unread badge count: the server's total, adjusted optimistically.
  int unreadCount = 0;

  int _currentPage = 1;
  int _lastPage = 1;
  bool isLoadingMore = false;
  bool get hasMore => _currentPage < _lastPage;

  /// Bumped by every first-page load so a page-N answer that was requested
  /// before it is dropped instead of being appended to the fresh list.
  int _generation = 0;

  /// An FCM arrived and the list has not been refetched since.
  bool _hasPendingUpdate = false;
  DateTime? _lastFetchAt;
  bool _isSilentSyncing = false;

  List<AppNotification> get filteredNotifications => switch (readFilter) {
    NotificationReadFilter.all => _items,
    NotificationReadFilter.read => _items.where((n) => n.isRead).toList(),
    NotificationReadFilter.unread => _items.where((n) => !n.isRead).toList(),
  };

  int countFor(NotificationReadFilter filter) => switch (filter) {
    NotificationReadFilter.all => _items.length,
    NotificationReadFilter.read => _items.where((n) => n.isRead).length,
    NotificationReadFilter.unread => _items.where((n) => !n.isRead).length,
  };

  /// Should the notifications screen fetch when it opens?
  /// Covers: empty list, a pending FCM update, or stale data.
  bool get shouldRefreshOnOpen =>
      _items.isEmpty ||
      _hasPendingUpdate ||
      _lastFetchAt == null ||
      DateTime.now().difference(_lastFetchAt!) > _staleAfter;

  @override
  Future<void> close() {
    if (activeInstance == this) activeInstance = null;
    return super.close();
  }

  void setReadFilter(NotificationReadFilter filter) {
    if (filter == readFilter) return;
    readFilter = filter;
    emit(NotificationsChanged());
  }

  /// First load for the badge, once the signed-in layout is on screen.
  void loadIfNeeded() {
    if (GuestGuard.isGuest || state is! NotificationsInitial) return;
    getNotifications();
  }

  Future<void> getNotifications() => _loadFirstPage(silent: false);

  Future<void> refresh() => getNotifications();

  /// Refetch page 1 without showing the loading state, keeping whatever
  /// the user sees on screen while the new notification fades in.
  Future<void> silentRefresh() async {
    if (_isSilentSyncing || isClosed || GuestGuard.isGuest) return;
    _isSilentSyncing = true;
    try {
      await _loadFirstPage(silent: true);
    } finally {
      _isSilentSyncing = false;
    }
  }

  /// A notification was tapped in the system tray: refetch when the screen
  /// opens. The badge isn't bumped; the server count is authoritative.
  void markPendingUpdate() => _hasPendingUpdate = true;

  /// An FCM arrived while the app is in the foreground: bump the badge now
  /// so Home shows it, then sync the list in the background.
  void onNewNotificationArrived() {
    if (GuestGuard.isGuest || isClosed) return;
    _hasPendingUpdate = true;
    unreadCount++;
    emit(NotificationsChanged());
    silentRefresh();
  }

  @override
  void onLoggedOut() {
    _generation++; // Drops any page still loading.
    _items = const [];
    unreadCount = 0;
    readFilter = NotificationReadFilter.all;
    _currentPage = _lastPage = 1;
    isLoadingMore = false;
    _hasPendingUpdate = false;
    _lastFetchAt = null;
    emit(NotificationsInitial());
  }

  Future<void> _loadFirstPage({required bool silent}) async {
    final generation = ++_generation;
    isLoadingMore = false;
    if (!silent) emit(NotificationsLoading());

    final result = await _repo.getNotifications();
    if (isClosed || generation != _generation) return;
    result.fold(
      (failure) {
        logWarning('NotificationsCubit load failed: ${failure.errMessage}');
        // A failed silent sync keeps the optimistic badge until the next load.
        if (!silent) emit(NotificationsError(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          if (!silent) {
            emit(NotificationsError(model.message ?? _fallbackError));
          }
          return;
        }
        final page = model.data ?? const NotificationsPage();
        _items = List.unmodifiable(page.notifications);
        _setPagination(page.pagination, requested: 1);
        unreadCount = page.unreadCount ?? _unreadLoaded;
        _lastFetchAt = DateTime.now();
        _hasPendingUpdate = false;
        emit(NotificationsSuccess());
      },
    );
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    final generation = _generation;
    final requested = _currentPage + 1;
    isLoadingMore = true;
    emit(NotificationsLoadingMore());

    final result = await _repo.getNotifications(page: requested);
    if (isClosed || generation != _generation) return;
    isLoadingMore = false;
    result.fold(
      (failure) {
        logWarning('NotificationsCubit loadMore failed: ${failure.errMessage}');
        emit(NotificationsLoadMoreError(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(NotificationsLoadMoreError(model.message ?? _fallbackError));
          return;
        }
        final page = model.data ?? const NotificationsPage();
        // A notification that arrived since page 1 shifts the server's
        // pages, so the first entries here may already be loaded.
        final loadedIds = {for (final n in _items) n.id};
        _items = List.unmodifiable([
          ..._items,
          ...page.notifications.where(
            (n) => n.id == null || !loadedIds.contains(n.id),
          ),
        ]);
        _setPagination(page.pagination, requested: requested);
        unreadCount = page.unreadCount ?? _unreadLoaded;
        emit(NotificationsSuccess());
      },
    );
  }

  Future<void> markAsRead(String? id) async {
    if (id == null) return;
    final target = _items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    _setRead(id, true);
    if (unreadCount > 0) unreadCount--;
    emit(NotificationsChanged());

    final epoch = sessionEpoch;
    final result = await _repo.markAsRead(id);
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold((failure) {
      logWarning('NotificationsCubit markAsRead failed: ${failure.errMessage}');
      _setRead(id, false);
      unreadCount++;
      emit(NotificationsChanged());
    }, (_) {});
  }

  Future<void> markAllAsRead() async {
    final unreadIds = {
      for (final n in _items)
        if (!n.isRead) n.id,
    };
    final previousUnread = unreadCount;
    _items = List.unmodifiable(_items.map((n) => n.copyWith(isRead: true)));
    unreadCount = 0;
    emit(NotificationsChanged());

    final epoch = sessionEpoch;
    final result = await _repo.markAllAsRead();
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold((failure) {
      logWarning(
        'NotificationsCubit markAllAsRead failed: ${failure.errMessage}',
      );
      _items = List.unmodifiable(
        _items.map(
          (n) => unreadIds.contains(n.id) ? n.copyWith(isRead: false) : n,
        ),
      );
      unreadCount = previousUnread;
      emit(NotificationsChanged());
    }, (_) {});
  }

  Future<void> deleteNotification(String? id) async {
    if (id == null) return;
    final index = _items.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final removed = _items[index];

    _items = List.unmodifiable([..._items]..removeAt(index));
    if (!removed.isRead && unreadCount > 0) unreadCount--;
    emit(NotificationsChanged());

    final epoch = sessionEpoch;
    final result = await _repo.delete(id);
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold((failure) {
      logWarning('NotificationsCubit delete failed: ${failure.errMessage}');
      final at = index.clamp(0, _items.length);
      _items = List.unmodifiable([..._items]..insert(at, removed));
      if (!removed.isRead) unreadCount++;
      emit(NotificationsChanged());
    }, (_) {});
  }

  Future<void> deleteAllNotifications() async {
    if (_items.isEmpty) return;
    final previousItems = _items;
    final previousUnread = unreadCount;
    _items = const [];
    unreadCount = 0;
    emit(NotificationsChanged());

    final epoch = sessionEpoch;
    final result = await _repo.deleteAll();
    if (isClosed || sessionEndedSince(epoch)) return;
    result.fold(
      (failure) {
        logWarning(
          'NotificationsCubit deleteAll failed: ${failure.errMessage}',
        );
        _items = previousItems;
        unreadCount = previousUnread;
        emit(NotificationsChanged());
      },
      // Nothing is left on the server, so there are no more pages either.
      (_) => _currentPage = _lastPage = 1,
    );
  }

  int get _unreadLoaded => _items.where((n) => !n.isRead).length;

  void _setPagination(Pagination? pagination, {required int requested}) {
    _currentPage = pagination?.currentPage ?? requested;
    _lastPage = pagination?.lastPage ?? _currentPage;
  }

  void _setRead(String id, bool isRead) {
    _items = List.unmodifiable(
      _items.map((n) => n.id == id ? n.copyWith(isRead: isRead) : n),
    );
  }
}
