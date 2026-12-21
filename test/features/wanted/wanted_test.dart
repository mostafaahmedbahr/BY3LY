import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/app_services/local_services/wanted_changes.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/ad_form_step.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';
import 'package:by3ly/features/home/data/models/home_model.dart';
import 'package:by3ly/features/home/presentation/views/home_widgets/home_wanted_section.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:by3ly/features/wanted/data/models/wanted_model.dart';
import 'package:by3ly/features/wanted/data/models/wanted_request.dart';
import 'package:by3ly/features/wanted/data/repos/wanted_repo.dart';
import 'package:by3ly/features/wanted/presentation/view_model/add_wanted_cubit.dart';
import 'package:by3ly/features/wanted/presentation/view_model/wanted_cubit.dart';
import 'package:by3ly/features/wanted/presentation/view_model/wanted_details_cubit.dart';
import 'package:by3ly/features/wanted/presentation/view_model/wanted_details_states.dart';
import 'package:by3ly/features/wanted/presentation/view_model/wanted_states.dart';
import 'package:by3ly/features/wanted/presentation/views/wanted_widgets/wanted_card.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/helpers/core_test_harness.dart';
import '../addAdvertisements/add_new_ad_test.dart'
    show FakeAddAdvertisementsRepos;

Map<String, dynamic> wantedJson(int id) => {
  'id': id,
  'type': 'wanted',
  'name': 'محتاج عربية ملاكي مستعملة بحالة كويسة جدا $id',
  'desc': 'بدور على عربية',
  'description': 'بدور على عربية',
  'category': 'عربيات',
  'sub_category': 'ملاكي',
  'city': 'القاهرة',
  'center': 'مدينة نصر',
  'image': 'https://example.com/41',
  'images': [
    {'id': 41, 'image': 'https://example.com/41'},
  ],
  'requester': {'id': 8, 'name': 'أحمد', 'can_chat': true, 'can_call': false},
  'date': '2026-12-18T12:00:00.000000Z',
};

class FakeWantedRepo implements WantedRepo {
  final listCalls = <(int, String, ProductsFilter)>[];
  final added = <WantedRequest>[];
  int mineCalls = 0;
  int totalPages = 2;
  Either<Failure, GeneralModel> writeResult = right(
    GeneralModel(status: true, message: 'ok'),
  );
  bool failNext = false;

  Either<Failure, WantedListModel> _page(int page) {
    if (failNext) {
      failNext = false;
      return left(ServerFailure('offline'));
    }
    return right(
      WantedListModel.fromJson({
        'status': true,
        'data': {
          'wanted': [wantedJson(page)],
          'pagination': {'total_pages': totalPages, 'current_page': page},
        },
      }),
    );
  }

  @override
  Future<Either<Failure, WantedListModel>> getWanted({
    int page = 1,
    String search = '',
    ProductsFilter filter = const ProductsFilter.empty(),
  }) async {
    listCalls.add((page, search, filter));
    return _page(page);
  }

  @override
  Future<Either<Failure, WantedListModel>> getMyWanted({int page = 1}) async {
    mineCalls++;
    return _page(page);
  }

  @override
  Future<Either<Failure, WantedDetailsModel>> getWantedDetails({
    required int wantedId,
  }) async => right(
    WantedDetailsModel.fromJson(
      wantedId == 404
          ? {'status': false, 'number': 404, 'message': 'غير موجود'}
          : {
              'status': true,
              'data': {'wanted': wantedJson(wantedId)},
            },
    ),
  );

  @override
  Future<Either<Failure, GeneralModel>> addWanted(WantedRequest request) async {
    added.add(request);
    return writeResult;
  }

  @override
  Future<Either<Failure, GeneralModel>> deleteWanted({
    required int wantedId,
  }) async => writeResult;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  late FakeWantedRepo repo;
  setUp(() => repo = FakeWantedRepo());

  test('parses a request, and home keeps it apart from the ads', () {
    final wanted = WantedModel.fromJson(wantedJson(12));
    expect(wanted.location, 'القاهرة - مدينة نصر');
    expect(wanted.day, '2026-12-18');
    expect(wanted.galleryUrls, ['https://example.com/41']);
    expect(wanted.requester?.canChat, isTrue);

    final home = HomeDataModel.fromJson({
      'latest': <Object>[],
      'wanted': [wantedJson(12)],
    });
    expect(home.latest, isEmpty);
    expect(home.wanted!.single.id, 12);
  });

  group('WantedCubit', () {
    test('appends pages and stops at the last one', () async {
      final cubit = WantedCubit(repo);
      await cubit.fetch();
      await cubit.loadMore();
      await cubit.loadMore();
      expect(cubit.state.items.map((w) => w.id), [1, 2]);
      expect(repo.listCalls, hasLength(2));
      await cubit.close();
    });

    test('a failed next page keeps the list and can be retried', () async {
      final cubit = WantedCubit(repo);
      await cubit.fetch();
      repo.failNext = true;
      await cubit.loadMore();
      expect(cubit.state.status, WantedStatus.success);
      expect(cubit.state.error, 'offline');
      expect(cubit.state.items, hasLength(1));
      await cubit.loadMore();
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.error, isNull);
      await cubit.close();
    });

    test('search is debounced and keeps the filter', () async {
      final cubit = WantedCubit(repo);
      cubit.applyFilter(const ProductsFilter(cityId: 3));
      cubit
        ..search('عر')
        ..search('عربية ');
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(repo.listCalls, hasLength(2));
      final (_, search, filter) = repo.listCalls.last;
      expect(search, 'عربية');
      expect(filter.cityId, 3);
      await cubit.close();
    });

    test('my requests reload after a change', () async {
      final cubit = WantedCubit(repo, mine: true);
      await cubit.fetch();
      WantedChanges.notify();
      await pumpEventQueue();
      expect(repo.mineCalls, 2);
      expect(repo.listCalls, isEmpty);
      await cubit.close();
    });
  });

  group('WantedDetailsCubit', () {
    test('a missing request shows the server message', () async {
      final cubit = WantedDetailsCubit(repo, wantedId: 404);
      await cubit.fetch();
      expect((cubit.state as WantedDetailsError).message, 'غير موجود');
      await cubit.close();
    });

    test('only a successful delete notifies', () async {
      var notified = 0;
      final sub = WantedChanges.stream.listen((_) => notified++);
      final cubit = WantedDetailsCubit(repo, wantedId: 1);

      repo.writeResult = right(GeneralModel(status: false, message: 'no'));
      await cubit.delete();
      expect((cubit.state as DeleteWantedError).message, 'no');

      repo.writeResult = right(GeneralModel(status: true));
      await cubit.delete();
      expect(cubit.state, isA<DeleteWantedSuccess>());
      await pumpEventQueue();
      expect(notified, 1);
      await sub.cancel();
      await cubit.close();
    });
  });

  test(
    'AddWantedCubit needs no price or photos and spares AdsChanges',
    () async {
      final cubit = AddWantedCubit(repo, FakeAddAdvertisementsRepos());
      var ads = 0;
      var wanted = 0;
      final subs = [
        AdsChanges.stream.listen((_) => ads++),
        WantedChanges.stream.listen((_) => wanted++),
      ];

      expect(cubit.imagesLimit, 10);
      await cubit.submitWanted();
      expect(repo.added, isEmpty);
      expect(cubit.validate(), AdFormError.categoryRequired);

      cubit
        ..selectCategory(1)
        ..selectSubCategory(2)
        ..selectCity(3)
        ..selectCenter(4);
      cubit.nameCon.text = ' عربية ';
      cubit.descCon.text = 'وصف';
      expect(cubit.validate(), isNull);
      await cubit.submitWanted();
      await pumpEventQueue();

      expect(cubit.state, isA<AddNewAdSuccessState>());
      expect(repo.added.single.toFields(), {
        'name': 'عربية',
        'description': 'وصف',
        'category_id': 1,
        'sub_category_id': 2,
        'city_id': 3,
        'center_id': 4,
      });
      expect((ads, wanted), (0, 1));
      for (final sub in subs) {
        await sub.cancel();
      }
      await cubit.close();
    },
  );

  for (final (:locale, :dark) in kLocaleThemeMatrix) {
    testWidgets('cards fit ${describeVariant(locale, dark)}', (tester) async {
      final item = WantedModel.fromJson(wantedJson(1));
      await pumpCoreWidget(
        tester,
        ListView(
          children: [
            HomeWantedSection(wanted: [item, item]),
            WantedCard(wanted: item),
          ],
        ),
        locale: locale,
        dark: dark,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(item.name!), findsWidgets);
    });
  }
}
