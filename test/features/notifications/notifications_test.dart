import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/notifications/data/models/notifications_model.dart';
import 'package:by3ly/features/notifications/data/repos/notifications_repo.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:by3ly/features/notifications/presentation/view_model/notifications_states.dart';
import 'package:by3ly/features/notifications/presentation/views/notifications_view.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _item(String id, {bool isRead = false}) => {
  'id': id,
  'title': 'إشعار $id',
  'body': 'body $id',
  'is_read': isRead,
  'created_at': '2026-11-0$id 10:00:00',
};

class FakeNotificationsRepo implements NotificationsRepo {
  FakeNotificationsRepo({List<Map<String, dynamic>>? items, this.perPage = 15})
    : items = items ?? [_item('1'), _item('2', isRead: true), _item('3')];

  /// Simulated server-side list.
  final List<Map<String, dynamic>> items;
  final int perPage;

  int getCalls = 0;
  int markReadCalls = 0;
  int markAllReadCalls = 0;
  int deleteOneCalls = 0;
  int deleteAllCalls = 0;

  /// Every call fails with a network error.
  bool shouldFail = false;

  /// Calls reach the server but it answers `status: false`.
  bool statusFalse = false;

  @override
  Future<Either<Failure, NotificationsModel>> getNotifications({
    int page = 1,
    int perPage = 15,
    String type = NotificationsRepo.defaultType,
  }) async {
    getCalls++;
    if (shouldFail) return Left(ServerFailure('offline'));
    if (statusFalse) {
      return Right(
        NotificationsModel.fromJson({'status': false, 'message': 'rejected'}),
      );
    }
    final size = this.perPage;
    final lastPage = items.isEmpty ? 1 : (items.length / size).ceil();
    final pageItems = items.skip((page - 1) * size).take(size).toList();
    return Right(
      NotificationsModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'notifications': pageItems,
          'pagination': {
            'current_page': page,
            'last_page': lastPage,
            'per_page': size,
            'total': items.length,
          },
          'unread_count': items.where((n) => n['is_read'] != true).length,
        },
      }),
    );
  }

  Either<Failure, Unit>? _writeFailure() {
    if (shouldFail) return Left(ServerFailure('offline'));
    if (statusFalse) return Left(ServerFailure('rejected'));
    return null;
  }

  @override
  Future<Either<Failure, Unit>> markAsRead(String notificationId) async {
    markReadCalls++;
    if (_writeFailure() case final failure?) return failure;
    for (final n in items) {
      if (n['id'] == notificationId) n['is_read'] = true;
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markAllAsRead() async {
    markAllReadCalls++;
    if (_writeFailure() case final failure?) return failure;
    for (final n in items) {
      n['is_read'] = true;
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> delete(String notificationId) async {
    deleteOneCalls++;
    if (_writeFailure() case final failure?) return failure;
    items.removeWhere((n) => n['id'] == notificationId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteAll() async {
    deleteAllCalls++;
    if (_writeFailure() case final failure?) return failure;
    items.clear();
    return const Right(unit);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    await EasyLocalization.ensureInitialized();
  });

  group('NotificationsModel parsing', () {
    test('full envelope with pagination parses', () {
      final model = NotificationsModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'notifications': [
            {'id': '7', 'title': 'x', 'body': 'y', 'is_read': false},
          ],
          'pagination': {'current_page': 1, 'last_page': 3, 'per_page': 15},
          'unread_count': 1,
        },
      });
      expect(model.status, isTrue);
      expect(model.data?.notifications.length, 1);
      expect(model.data?.pagination?.lastPage, 3);
      expect(model.data?.unreadCount, 1);
    });

    test('junk entries inside the notifications list are skipped', () {
      final model = NotificationsModel.fromJson({
        'status': true,
        'data': {
          'notifications': [
            {'id': '1', 'title': 'ok'},
            'junk',
            123,
          ],
        },
      });
      expect(model.data?.notifications.length, 1);
    });

    test('data as a List does not crash the envelope', () {
      final model = NotificationsModel.fromJson({'status': true, 'data': []});
      expect(model.status, isTrue);
      expect(model.data, isNull);
    });

    test('read_at presence marks a notification as read', () {
      final model = NotificationsModel.fromJson({
        'status': true,
        'data': {
          'notifications': [
            {'id': '1', 'title': 'x', 'read_at': '2026-11-01 10:00:00'},
          ],
        },
      });
      expect(model.data!.notifications.single.isRead, isTrue);
    });

    test('status 0/1/"true" parse correctly', () {
      expect(NotificationsModel.fromJson({'status': 1}).status, isTrue);
      expect(NotificationsModel.fromJson({'status': 'true'}).status, isTrue);
      expect(NotificationsModel.fromJson({'status': 0}).status, isFalse);
    });
  });

  group('NotificationsCubit', () {
    test('getNotifications replaces the list and syncs unreadCount', () async {
      final cubit = NotificationsCubit(FakeNotificationsRepo());

      await cubit.getNotifications();

      expect(cubit.state, isA<NotificationsSuccess>());
      expect(cubit.notifications.length, 3);
      expect(cubit.unreadCount, 2);
      expect(cubit.hasMore, isFalse);
    });

    test('server failure emits error with message', () async {
      final cubit = NotificationsCubit(
        FakeNotificationsRepo()..shouldFail = true,
      );

      await cubit.getNotifications();

      expect(cubit.state, isA<NotificationsError>());
      expect((cubit.state as NotificationsError).error, 'offline');
    });

    test('status false surfaces error with server message', () async {
      final cubit = NotificationsCubit(
        FakeNotificationsRepo()..statusFalse = true,
      );

      await cubit.getNotifications();

      expect(cubit.state, isA<NotificationsError>());
      expect((cubit.state as NotificationsError).error, 'rejected');
    });

    test('failed reload keeps the loaded list', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      repo.shouldFail = true;
      await cubit.refresh();

      expect(cubit.state, isA<NotificationsError>());
      expect(cubit.notifications.length, 3);
    });

    test('loadMore appends the next page until the last one', () async {
      final repo = FakeNotificationsRepo(
        items: [for (var i = 1; i <= 5; i++) _item('$i')],
        perPage: 2,
      );
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();
      expect(cubit.notifications.map((n) => n.id), ['1', '2']);
      expect(cubit.hasMore, isTrue);

      await cubit.loadMore();
      await cubit.loadMore();
      await cubit.loadMore(); // past the last page: no request

      expect(cubit.notifications.map((n) => n.id), ['1', '2', '3', '4', '5']);
      expect(cubit.hasMore, isFalse);
      expect(repo.getCalls, 3);
    });

    test('loadMore failure emits LoadMoreError and keeps the list', () async {
      final repo = FakeNotificationsRepo(
        items: [for (var i = 1; i <= 4; i++) _item('$i')],
        perPage: 2,
      );
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      repo.shouldFail = true;
      await cubit.loadMore();

      expect(cubit.state, isA<NotificationsLoadMoreError>());
      expect(cubit.notifications.length, 2);
      expect(cubit.isLoadingMore, isFalse);
    });

    test('markAsRead flips the item and drops unreadCount', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      await cubit.markAsRead('1');

      expect(repo.markReadCalls, 1);
      expect(cubit.unreadCount, 1);
      expect(cubit.notifications.firstWhere((n) => n.id == '1').isRead, isTrue);
    });

    test('markAsRead rolls back when the server rejects it', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      repo.statusFalse = true;
      await cubit.markAsRead('1');

      expect(cubit.unreadCount, 2);
      expect(
        cubit.notifications.firstWhere((n) => n.id == '1').isRead,
        isFalse,
      );
    });

    test('markAsRead on an already-read item makes no request', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      await cubit.markAsRead('2');

      expect(repo.markReadCalls, 0);
      expect(cubit.unreadCount, 2);
    });

    test('markAllAsRead flips everything', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      await cubit.markAllAsRead();

      expect(repo.markAllReadCalls, 1);
      expect(cubit.unreadCount, 0);
      expect(cubit.notifications.every((n) => n.isRead), isTrue);
    });

    test('markAllAsRead failure restores only the unread items', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      repo.shouldFail = true;
      await cubit.markAllAsRead();

      expect(cubit.unreadCount, 2);
      expect(cubit.notifications.map((n) => n.isRead), [false, true, false]);
    });

    test(
      'deleteNotification removes the item locally and decrements unread',
      () async {
        final repo = FakeNotificationsRepo();
        final cubit = NotificationsCubit(repo);
        await cubit.getNotifications();

        await cubit.deleteNotification('1'); // unread

        expect(repo.deleteOneCalls, 1);
        expect(cubit.notifications.length, 2);
        expect(cubit.unreadCount, 1);
      },
    );

    test('deleteNotification failure puts the item back in place', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      repo.shouldFail = true;
      await cubit.deleteNotification('2');

      expect(cubit.notifications.map((n) => n.id), ['1', '2', '3']);
      expect(cubit.unreadCount, 2);
    });

    test('deleteAllNotifications clears, and restores on failure', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);
      await cubit.getNotifications();

      repo.shouldFail = true;
      await cubit.deleteAllNotifications();
      expect(cubit.notifications.length, 3);
      expect(cubit.unreadCount, 2);

      repo.shouldFail = false;
      await cubit.deleteAllNotifications();
      expect(repo.deleteAllCalls, 2);
      expect(cubit.notifications, isEmpty);
      expect(cubit.unreadCount, 0);
    });

    test('read filter applies client-side', () async {
      final cubit = NotificationsCubit(FakeNotificationsRepo());
      await cubit.getNotifications();

      cubit.setReadFilter(NotificationReadFilter.read);
      expect(cubit.filteredNotifications.map((n) => n.id), ['2']);
      expect(cubit.countFor(NotificationReadFilter.read), 1);

      cubit.setReadFilter(NotificationReadFilter.unread);
      expect(cubit.filteredNotifications.map((n) => n.id), ['1', '3']);
      expect(cubit.countFor(NotificationReadFilter.all), 3);
    });

    test('shouldRefreshOnOpen is false right after a load', () async {
      final cubit = NotificationsCubit(FakeNotificationsRepo());
      expect(cubit.shouldRefreshOnOpen, isTrue);

      await cubit.getNotifications();
      expect(cubit.shouldRefreshOnOpen, isFalse);

      cubit.markPendingUpdate();
      expect(cubit.shouldRefreshOnOpen, isTrue);
    });

    test('loadIfNeeded fetches only from the initial state', () async {
      final repo = FakeNotificationsRepo();
      final cubit = NotificationsCubit(repo);

      cubit.loadIfNeeded();
      await Future<void>.delayed(Duration.zero);
      cubit.loadIfNeeded();
      await Future<void>.delayed(Duration.zero);

      expect(repo.getCalls, 1);
    });
  });

  group('NotificationsView', () {
    Widget app(NotificationsCubit cubit) {
      return ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => EasyLocalization(
          startLocale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          fallbackLocale: const Locale('en'),
          assetLoader: const CodegenLoader(),
          child: Builder(
            builder: (context) => BlocProvider(
              create: (_) => cubit,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: const NotificationsView(),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders items and read-status filter chips', (tester) async {
      final cubit = NotificationsCubit(FakeNotificationsRepo());
      await tester.pumpWidget(app(cubit));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('إشعار 1'), findsOneWidget);
      expect(find.text('إشعار 2'), findsOneWidget);
      expect(find.text(LocaleKeys.filterAll.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.filterUnread.tr()), findsOneWidget);
    });
  });
}
