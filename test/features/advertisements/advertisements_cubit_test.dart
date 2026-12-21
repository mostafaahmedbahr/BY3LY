import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:by3ly/features/advertisements/data/models/pause_resume_ad_model.dart';
import 'package:by3ly/features/advertisements/data/models/republish_advice_model.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos.dart';
import 'package:by3ly/features/advertisements/presentation/view_model/ads_tab.dart';
import 'package:by3ly/features/advertisements/presentation/view_model/advertisements_cubit.dart';
import 'package:by3ly/features/advertisements/presentation/view_model/advertisements_states.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory fake of the repository with configurable outcomes.
class FakeAdvertisementsRepo implements AdvertisementsRepo {
  int fetchCalls = 0;
  int deleteCalls = 0;
  int pauseCalls = 0;
  int resumeCalls = 0;

  bool fetchShouldFail = false;
  bool deleteShouldFail = false;
  bool pauseShouldFail = false;

  /// Artificial latency, used to overlap requests in time.
  Duration fetchDelay = Duration.zero;
  Duration deleteDelay = Duration.zero;

  static final _seedAds = <Ads>[
    Ads(
      id: 1,
      name: 'دراجة فيدرالية',
      desc: 'دراجة بحالة ممتازة',
      isPaused: false,
      rate: 5,
      countCommenets: 3,
      reviewsCount: 10,
    ),
    Ads(
      id: 2,
      name: 'تلفزيون سامسونج',
      desc: 'شاشة LED 55 بوصة',
      isPaused: true,
      rate: 4,
      countCommenets: 1,
      reviewsCount: 4,
    ),
    Ads(
      id: 3,
      name: 'آيفون 15',
      desc: 'iPhone 15 Pro Max 265GB - آيفون برو',
      isPaused: false,
      rate: 0,
      countCommenets: 0,
      reviewsCount: 0,
    ),
  ];

  /// Last requested page / page size, exposed for pagination assertions.
  int lastRequestedPage = 0;
  int lastRequestedPerPage = 0;

  /// When set, the fake emulates a backend that paginates its response.
  Pagination? pagination;

  /// Extra generated ads, used to exercise the local pagination fallback.
  int extraAdsCount = 0;

  @override
  Future<Either<Failure, MyAdsDataModel>> getMyAdsData({
    int page = 1,
    int perPage = 10,
  }) async {
    fetchCalls++;
    lastRequestedPage = page;
    lastRequestedPerPage = perPage;
    await Future<void>.delayed(fetchDelay);
    if (fetchShouldFail) {
      return Left(ServerFailure('fetch failed'));
    }
    final all = _seedAds.map((a) => Ads.fromJson(a.toJson())).toList();
    for (int i = 0; i < extraAdsCount; i++) {
      all.add(Ads(id: 100 + i, name: 'extra $i', isPaused: false));
    }
    final effectivePerPage = pagination?.perPage ?? perPage;
    final start = (page - 1) * effectivePerPage;
    final pageAds = pagination == null
        ? all
        : (start >= all.length
              ? <Ads>[]
              : all.skip(start).take(effectivePerPage).toList());
    final responsePagination = pagination == null
        ? null
        : Pagination(
            currentPage: page,
            lastPage: pagination!.lastPage,
            totalPages: pagination!.totalPages,
            perPage: pagination!.perPage,
            total: pagination!.total,
          );
    return Right(
      MyAdsDataModel(
        status: true,
        message: 'ok',
        data: MyAdsData(ads: pageAds, pagination: responsePagination),
      ),
    );
  }

  @override
  Future<Either<Failure, GeneralModel>> deleteAd({required int adId}) async {
    deleteCalls++;
    await Future<void>.delayed(deleteDelay);
    if (deleteShouldFail) {
      return Left(ServerFailure('delete failed'));
    }
    return Right(GeneralModel(status: true, message: 'deleted'));
  }

  @override
  Future<Either<Failure, PauseResumeAdModel>> pauseAd({
    required int adId,
  }) async {
    pauseCalls++;
    // Small delay so concurrent callers overlap in time.
    await Future<void>.delayed(const Duration(milliseconds: 60));
    if (pauseShouldFail) {
      return Left(ServerFailure('pause failed'));
    }
    return Right(
      PauseResumeAdModel(
        status: true,
        message: 'paused',
        data: PauseResumeAdData(adId: adId, isPaused: true, status: 0),
      ),
    );
  }

  @override
  Future<Either<Failure, PauseResumeAdModel>> resumeAd({
    required int adId,
  }) async {
    resumeCalls++;
    return Right(
      PauseResumeAdModel(
        status: true,
        message: 'resumed',
        data: PauseResumeAdData(adId: adId, isPaused: false, status: 1),
      ),
    );
  }

  @override
  Future<Either<Failure, RepublishAdviceModel>> getRepublishAdvice({
    required int adId,
  }) async => const Right(RepublishAdviceModel(status: true));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an expired ad is not active even when it is not paused', () {
    final ad = Ads.fromJson({'id': 1, 'is_paused': false, 'is_expired': true});
    expect(ad.isActive, isFalse);
    expect(Ads.fromJson({'id': 1, 'is_paused': false}).isActive, isTrue);
  });

  test('initial state is AdvertisementsInitState', () {
    final cubit = AdvertisementsCubit(FakeAdvertisementsRepo());
    expect(cubit.state, isA<AdvertisementsInitState>());
    cubit.close();
  });

  test('fetchMyAds populates the list and counters', () async {
    final repo = FakeAdvertisementsRepo();
    final cubit = AdvertisementsCubit(repo);

    await cubit.fetchMyAds();

    expect(repo.fetchCalls, 1);
    expect(cubit.state, isA<MyAdsSuccessState>());
    expect(cubit.countFor(AdsTab.all), 3);
    expect(cubit.countFor(AdsTab.active), 2);
    expect(cubit.countFor(AdsTab.inactive), 1);
    expect(cubit.countFor(AdsTab.all), 3);
    expect(cubit.countFor(AdsTab.active), 2);
    expect(cubit.countFor(AdsTab.inactive), 1);
    await cubit.close();
  });

  test('fetchMyAds failure emits MyAdsErrorState', () async {
    final repo = FakeAdvertisementsRepo()..fetchShouldFail = true;
    final cubit = AdvertisementsCubit(repo);

    await cubit.fetchMyAds();

    expect(cubit.state, isA<MyAdsErrorState>());
    expect(cubit.countFor(AdsTab.all), 0);
    await cubit.close();
  });

  test('visibleAds filters by the selected tab', () async {
    final cubit = AdvertisementsCubit(FakeAdvertisementsRepo());
    await cubit.fetchMyAds();

    cubit.selectTab(AdsTab.active); // active
    expect(cubit.visibleAds.map((a) => a.id), [1, 3]);

    cubit.selectTab(AdsTab.inactive); // inactive
    expect(cubit.visibleAds.map((a) => a.id), [2]);

    cubit.selectTab(AdsTab.all); // all
    expect(cubit.visibleAds.map((a) => a.id), [1, 2, 3]);
    await cubit.close();
  });

  test('visibleAds searches name and description case-insensitively', () async {
    final cubit = AdvertisementsCubit(FakeAdvertisementsRepo());
    await cubit.fetchMyAds();

    cubit.search('سامسونج');
    expect(cubit.visibleAds.map((a) => a.id), [2]);

    cubit.search('IPHONE');
    expect(cubit.visibleAds.map((a) => a.id), [3]);

    cubit.search('آيفون');
    expect(cubit.visibleAds.map((a) => a.id), [3]);

    cubit.search('   ');
    expect(cubit.visibleAds.length, 3);
    await cubit.close();
  });

  test('visibleAds combines tab and search', () async {
    final cubit = AdvertisementsCubit(FakeAdvertisementsRepo());
    await cubit.fetchMyAds();

    cubit.selectTab(AdsTab.active); // active tab
    cubit.search('آيفون');
    expect(cubit.visibleAds.map((a) => a.id), [3]);

    cubit.search('سامسونج');
    expect(cubit.visibleAds, isEmpty);
    await cubit.close();
  });

  test(
    'pauseAd success flips the cached ad to paused and emits success',
    () async {
      final repo = FakeAdvertisementsRepo();
      final cubit = AdvertisementsCubit(repo);
      await cubit.fetchMyAds();

      await cubit.pauseAd(adId: 1);

      expect(repo.pauseCalls, 1);
      expect(cubit.state, isA<PauseResumeAdSuccessState>());
      expect(cubit.ads.firstWhere((a) => a.id == 1).isPaused, isTrue);
      expect(cubit.countFor(AdsTab.active), 1);
      expect(cubit.countFor(AdsTab.inactive), 2);
      await cubit.close();
    },
  );

  test('resumeAd success flips the cached ad to active', () async {
    final repo = FakeAdvertisementsRepo();
    final cubit = AdvertisementsCubit(repo);
    await cubit.fetchMyAds(); // ad id 2 starts paused

    await cubit.resumeAd(adId: 2);

    expect(repo.resumeCalls, 1);
    expect(cubit.state, isA<PauseResumeAdSuccessState>());
    expect(cubit.ads.firstWhere((a) => a.id == 2).isPaused, isFalse);
    await cubit.close();
  });

  test('pauseAd failure emits error and keeps the list untouched', () async {
    final repo = FakeAdvertisementsRepo()..pauseShouldFail = true;
    final cubit = AdvertisementsCubit(repo);
    await cubit.fetchMyAds();

    await cubit.pauseAd(adId: 1);

    expect(cubit.state, isA<PauseResumeAdErrorState>());
    expect(cubit.ads.firstWhere((a) => a.id == 1).isPaused, isFalse);
    await cubit.close();
  });

  test('concurrent pause calls trigger only one network request', () async {
    final repo = FakeAdvertisementsRepo();
    final cubit = AdvertisementsCubit(repo);
    await cubit.fetchMyAds();

    final first = cubit.pauseAd(adId: 1);
    final second = cubit.pauseAd(adId: 1);
    await Future.wait([first, second]);

    expect(repo.pauseCalls, 1);
    await cubit.close();
  });

  test(
    'deleteAd success removes the ad from the list and emits success',
    () async {
      final repo = FakeAdvertisementsRepo();
      final cubit = AdvertisementsCubit(repo);
      await cubit.fetchMyAds();

      await cubit.deleteAd(adId: 1);

      expect(repo.deleteCalls, 1);
      expect(cubit.state, isA<DeleteAdSuccessState>());
      expect(cubit.ads.map((a) => a.id), [2, 3]);
      expect(cubit.countFor(AdsTab.all), 2);
      await cubit.close();
    },
  );

  test('deleteAd failure keeps the ad and emits error', () async {
    final repo = FakeAdvertisementsRepo()..deleteShouldFail = true;
    final cubit = AdvertisementsCubit(repo);
    await cubit.fetchMyAds();

    await cubit.deleteAd(adId: 1);

    expect(cubit.state, isA<DeleteAdErrorState>());
    expect(cubit.ads.map((a) => a.id), [1, 2, 3]);
    await cubit.close();
  });

  test('server pagination appends pages and stops at the last page', () async {
    final repo = FakeAdvertisementsRepo()
      ..pagination = Pagination(
        currentPage: 1,
        lastPage: 2,
        perPage: 2,
        total: 3,
      );
    final cubit = AdvertisementsCubit(repo);

    await cubit.fetchMyAds();
    expect(repo.lastRequestedPage, 1);
    expect(cubit.ads.map((a) => a.id), [1, 2]);
    expect(cubit.currentPage, 1);
    expect(cubit.lastPage, 2);
    expect(cubit.hasMore, isTrue);

    await cubit.fetchMyAds(loadMore: true);
    expect(repo.lastRequestedPage, 2);
    expect(cubit.ads.map((a) => a.id), [1, 2, 3]);
    expect(cubit.currentPage, 2);
    expect(cubit.hasMore, isFalse);

    // No extra request once the last page is reached.
    await cubit.fetchMyAds(loadMore: true);
    expect(repo.fetchCalls, 2);
    await cubit.close();
  });

  test('total_pages from the API is used when last_page is absent', () async {
    final repo = FakeAdvertisementsRepo()
      ..pagination = Pagination(
        currentPage: 1,
        totalPages: 2,
        perPage: 2,
        total: 3,
      );
    final cubit = AdvertisementsCubit(repo);

    await cubit.fetchMyAds();
    expect(cubit.lastPage, 2);
    expect(cubit.hasMore, isTrue);

    await cubit.fetchMyAds(loadMore: true);
    expect(cubit.ads.map((a) => a.id), [1, 2, 3]);
    expect(cubit.hasMore, isFalse);
    await cubit.close();
  });

  test(
    'load-more failure keeps loaded ads and emits pagination error',
    () async {
      final repo = FakeAdvertisementsRepo()
        ..pagination = Pagination(
          currentPage: 1,
          lastPage: 2,
          perPage: 2,
          total: 3,
        );
      final cubit = AdvertisementsCubit(repo);
      await cubit.fetchMyAds();

      repo.fetchShouldFail = true;
      await cubit.fetchMyAds(loadMore: true);

      expect(cubit.state, isA<MyAdsLoadMoreErrorState>());
      expect(cubit.ads.map((a) => a.id), [1, 2]);
      expect(cubit.isLoadingMore, isFalse);
      await cubit.close();
    },
  );

  test('backend without pagination info is paginated locally', () async {
    final repo = FakeAdvertisementsRepo()..extraAdsCount = 12;
    final cubit = AdvertisementsCubit(repo);

    await cubit.fetchMyAds();
    expect(repo.lastRequestedPerPage, AdvertisementsCubit.adsPerPage);
    expect(cubit.ads.length, AdvertisementsCubit.adsPerPage);
    expect(cubit.lastPage, 2);
    expect(cubit.hasMore, isTrue);

    await cubit.fetchMyAds(loadMore: true);
    expect(cubit.ads.length, 15);
    expect(cubit.currentPage, 2);
    expect(cubit.hasMore, isFalse);
    await cubit.close();
  });

  test('isBusy and the delete guard block a second delete', () async {
    final repo = FakeAdvertisementsRepo()
      ..deleteDelay = const Duration(milliseconds: 40);
    final cubit = AdvertisementsCubit(repo);
    await cubit.fetchMyAds();

    final first = cubit.deleteAd(adId: 1);
    expect(cubit.isDeleting(1), isTrue);
    expect(cubit.isBusy(1), isTrue);
    expect(cubit.isBusy(2), isFalse);
    final second = cubit.deleteAd(adId: 1);
    await Future.wait([first, second]);

    expect(repo.deleteCalls, 1);
    expect(cubit.isBusy(1), isFalse);
    await cubit.close();
  });

  test('a refresh drops a load-more page that was still in flight', () async {
    final repo = FakeAdvertisementsRepo()
      ..pagination = Pagination(currentPage: 1, lastPage: 2, perPage: 2);
    final cubit = AdvertisementsCubit(repo);
    await cubit.fetchMyAds();

    repo.fetchDelay = const Duration(milliseconds: 60);
    final loadMore = cubit.fetchMyAds(loadMore: true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    repo.fetchDelay = Duration.zero;
    await cubit.fetchMyAds(); // the refresh finishes first
    await loadMore;

    // Page 2 must not be appended to the refreshed page 1.
    expect(cubit.ads.map((a) => a.id), [1, 2]);
    expect(cubit.currentPage, 1);
    expect(cubit.isLoadingMore, isFalse);
    await cubit.close();
  });

  test('selecting the current tab again emits nothing', () async {
    final cubit = AdvertisementsCubit(FakeAdvertisementsRepo());
    await cubit.fetchMyAds();
    final emitted = <Object>[];
    final sub = cubit.stream.listen(emitted.add);

    cubit.selectTab(AdsTab.all);
    await Future<void>.delayed(Duration.zero);

    expect(emitted, isEmpty);
    await sub.cancel();
    await cubit.close();
  });

  group('models', () {
    test('MyAdsDataModel reads mixed-type values leniently', () {
      final model = MyAdsDataModel.fromJson({
        'status': 1,
        'message': 'ok',
        'data': {
          'ads': [
            {
              'id': '7',
              'is_paused': 'true',
              'is_urgent': 0,
              'rate': 4.0,
              'images': [
                {'id': 1, 'image': 'a.png'},
                'not-an-object',
              ],
            },
            'not-an-object',
          ],
          'pagination': {'current_page': '1', 'total_pages': 3},
        },
      });

      expect(model.status, isTrue);
      final ad = model.data!.ads!.single;
      expect(ad.id, 7);
      expect(ad.isPaused, isTrue);
      expect(ad.isActive, isFalse);
      expect(ad.isUrgent, isFalse);
      expect(ad.rate, 4);
      expect(ad.images!.single.image, 'a.png');
      expect(model.data!.pagination!.currentPage, 1);
      expect(model.data!.pagination!.resolvedLastPage, 3);
    });

    test('Ads survives a toJson / fromJson round trip', () {
      final ad = Ads(
        id: 3,
        name: 'n',
        isPaused: true,
        images: [Images(id: 1, image: 'x')],
        reviews: [AdReview(id: 2, rate: 5)],
      );
      expect(Ads.fromJson(ad.toJson()).toJson(), ad.toJson());
    });

    test('Pagination derives the last page from total / per_page', () {
      expect(Pagination(total: 21, perPage: 10).resolvedLastPage, 3);
      expect(Pagination(lastPage: 2, totalPages: 5).resolvedLastPage, 2);
      expect(Pagination().resolvedLastPage, isNull);
    });

    test('PauseResumeAdModel parses string values', () {
      final model = PauseResumeAdModel.fromJson({
        'status': 'true',
        'data': {'ad_id': '4', 'is_paused': '0', 'status': '1'},
      });
      expect(model.status, isTrue);
      expect(model.data!.adId, 4);
      expect(model.data!.isPaused, isFalse);
    });
  });

  group('Ads helpers', () {
    test('galleryUrls skips blanks and falls back to the cover', () {
      expect(
        Ads(
          images: [
            Images(image: ' a '),
            Images(image: ''),
          ],
        ).galleryUrls,
        ['a'],
      );
      expect(Ads(image: ' cover ', images: []).galleryUrls, ['cover']);
      expect(Ads().galleryUrls, isEmpty);
    });

    test('displayDescription prefers desc over description', () {
      expect(
        Ads(desc: 'short', description: 'long').displayDescription,
        'short',
      );
      expect(Ads(desc: '  ', description: 'long').displayDescription, 'long');
    });

    test('locationText and typeAndModel ignore empty parts', () {
      expect(Ads(location: '  ').locationText, isNull);
      expect(Ads(location: ' Cairo ').locationText, 'Cairo');
      expect(Ads(type: 'Car', model: ' ').typeAndModel, 'Car');
      expect(Ads(type: 'Car', model: '2020').typeAndModel, 'Car  •  2020');
    });
  });
}
