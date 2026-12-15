abstract class NotificationsStates {}

class NotificationsInitial extends NotificationsStates {}

/// First page is loading and nothing is shown yet (pull-to-refresh and
/// silent syncs keep the current list on screen).
class NotificationsLoading extends NotificationsStates {}

class NotificationsSuccess extends NotificationsStates {}

class NotificationsError extends NotificationsStates {
  NotificationsError(this.error);

  final String error;

  @override
  String toString() => 'NotificationsError(error: $error)';
}

class NotificationsLoadingMore extends NotificationsStates {}

class NotificationsLoadMoreError extends NotificationsStates {
  NotificationsLoadMoreError(this.error);

  final String error;

  @override
  String toString() => 'NotificationsLoadMoreError(error: $error)';
}

/// The loaded list, the read filter or the unread badge changed locally:
/// an optimistic read/delete (or its rollback), a filter switch, or an FCM
/// message bumping the badge before the silent sync lands.
class NotificationsChanged extends NotificationsStates {}
