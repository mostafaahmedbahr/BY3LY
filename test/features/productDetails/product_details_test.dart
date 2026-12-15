import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/productDetails/data/models/pause_resume_ad_model.dart';
import 'package:by3ly/features/productDetails/data/models/product_details_model.dart';
import 'package:by3ly/features/productDetails/data/models/rate_product_request.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo.dart';
import 'package:by3ly/features/productDetails/presentation/view_model/product_details_cubit.dart';
import 'package:by3ly/features/productDetails/presentation/view_model/product_details_states.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

final Map<String, dynamic> _fixture = {
  'status': true,
  'message': 'ok',
  'data': {
    'product': {
      'id': '41',
      'name': 'آيفون 15 برو ماكس',
      'desc': 'وصف الإعلان',
      'price': '45000',
      'image': 'p1.jpg',
      'status': '3',
      'is_urgent': '1',
      'isFavourite': false,
      'rate': 5,
      'reviews_count': '12',
      'views': '230',
      'created_at': '2026-02-01 12:00:00',
      'location': 'القاهرة',
      'type': 'هاتف',
      'model': 'Pro Max',
      'seller': {
        'id': '7',
        'name': 'أحمد محمود',
        'image': 's.png',
        'rating': '4',
        'reviews_count': '120',
      },
      'images': [
        {'id': '91', 'image': 'a.jpg'},
        {'id': '92', 'image': 'b.jpg'},
      ],
      'safety_tips': ['احذر النصب', 'الدفع عند الاستلام'],
    },
    'relatedProducts': [
      {'id': 51, 'name': 'قريب 1', 'price': '1000', 'image': 'r1.jpg'},
    ],
    'banners': [
      {'id': '5', 'image': 'ad.png', 'title': 'sponsored'},
    ],
  },
};

/// A copy of [_fixture] whose product map was changed by [edit]; the shared
/// fixture itself is never mutated.
Map<String, dynamic> _fixtureWith(void Function(Map<String, dynamic>) edit) {
  final data = Map<String, dynamic>.from(_fixture['data'] as Map);
  final product = Map<String, dynamic>.from(data['product'] as Map);
  edit(product);
  data['product'] = product;
  return {..._fixture, 'data': data};
}

class FakeProductDetailsRepo implements ProductDetailsRepo {
  int calls = 0;
  bool shouldFail = false;

  bool failRate = false;
  RateProductRequest? lastRateRequest;

  bool failPause = false;
  bool? pausedInResponse = true;
  final List<String> pauseCalls = [];

  @override
  Future<Either<Failure, ProductDetailsModel>> getProductDetailsData({
    required int productId,
    required String type,
  }) async {
    calls++;
    if (shouldFail) {
      return Left(ServerFailure('fetch failed'));
    }
    return Right(
      ProductDetailsModel.fromJson(Map<String, dynamic>.from(_fixture)),
    );
  }

  @override
  Future<Either<Failure, GeneralModel>> rateProduct(
    RateProductRequest request,
  ) async {
    lastRateRequest = request;
    if (failRate) return Left(ServerFailure('rate failed'));
    return Right(GeneralModel.fromJson({'status': true, 'message': 'thanks'}));
  }

  @override
  Future<Either<Failure, PauseResumeAdModel>> pauseAd({
    required int adId,
  }) async => _pause('pause:$adId');

  @override
  Future<Either<Failure, PauseResumeAdModel>> resumeAd({
    required int adId,
  }) async => _pause('resume:$adId');

  Either<Failure, PauseResumeAdModel> _pause(String call) {
    pauseCalls.add(call);
    if (failPause) return Left(ServerFailure('pause failed'));
    return Right(
      PauseResumeAdModel.fromJson({
        'status': true,
        'message': 'done',
        'data': {'ad_id': 41, 'is_paused': pausedInResponse},
      }),
    );
  }
}

class _StatusFalseRepo extends FakeProductDetailsRepo {
  @override
  Future<Either<Failure, ProductDetailsModel>> getProductDetailsData({
    required int productId,
    required String type,
  }) async =>
      Right(ProductDetailsModel.fromJson({'status': false, 'message': 'gone'}));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProductDetailsModel parsing', () {
    test('envelope and nested product parse with type coercion', () {
      final model = ProductDetailsModel.fromJson(_fixture);
      expect(model.status, isTrue);
      final product = model.data!.product!;
      expect(product.id, 41);
      expect(product.name, 'آيفون 15 برو ماكس');
      expect(product.status, 3);
      expect(product.isUrgent, isTrue);
      expect(product.views, 230);
      expect(product.seller!.id, 7);
      expect(product.seller!.rating, 4);
      expect(product.images!.length, 2);
      expect(model.data!.relatedProducts!.single.id, 51);
      expect(product.safetyTips, ['احذر النصب', 'الدفع عند الاستلام']);
    });

    test('non-map data is tolerated, not thrown', () {
      final model = ProductDetailsModel.fromJson({
        'status': '1',
        'data': 'nope',
      });
      expect(model.status, isTrue);
      expect(model.data, isNull);
    });

    test('garbage images entry is skipped rather than crashing', () {
      final json = _fixtureWith(
        (product) => product['images'] = [
          'garbage',
          {'id': '3', 'image': 'ok.jpg'},
        ],
      );
      expect(
        ProductDetailsModel.fromJson(json).data!.product!.images,
        hasLength(1),
      );
    });
    test('non-map seller and junk review entries are tolerated', () {
      final json = _fixtureWith((product) {
        product['seller'] = 'nope';
        product['reviews'] = [
          1,
          {'id': '2', 'rate': '5', 'commenet': 'great'},
        ];
        product['safety_tips'] = 'not a list';
      });

      final parsed = ProductDetailsModel.fromJson(json).data!.product!;
      expect(parsed.seller, isNull);
      expect(parsed.reviews!.single.comment, 'great');
      expect(parsed.safetyTips, isNull);
    });

    test('toJson keeps the backend keys', () {
      final product = ProductDetailsModel.fromJson(_fixture).data!.product!;
      final json = product.toJson();
      expect(json['id'], 41);
      expect(json.containsKey('countCommenets'), isTrue);
      expect(json['seller'], containsPair('name', 'أحمد محمود'));
    });
  });

  group('RateProductRequest', () {
    test('uses the backend key for the comment', () {
      const request = RateProductRequest(productId: 1, rate: 5, comment: 'x');
      expect(request.toJson(), {'product_id': 1, 'rate': 5, 'commenet': 'x'});
    });
  });

  group('PauseResumeAdModel', () {
    test('parses stringy flags', () {
      final model = PauseResumeAdModel.fromJson({
        'status': 1,
        'data': {'ad_id': '9', 'is_paused': '1', 'status': '2'},
      });
      expect(model.status, isTrue);
      expect(model.data!.adId, 9);
      expect(model.data!.isPaused, isTrue);
    });
  });

  group('ProductDetailsCubit', () {
    test('initial state and selectImage', () async {
      final cubit = ProductDetailsCubit(FakeProductDetailsRepo());
      expect(cubit.state, isA<ProductDetailsInitialState>());
      expect(cubit.imageIndex, 0);

      final events = <ProductDetailsStates>[];
      final sub = cubit.stream.listen(events.add);
      cubit.selectImage(2);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.imageIndex, 2);
      expect(events.single, isA<ProductDetailsImageChangedState>());
      await sub.cancel();
      await cubit.close();
    });

    test('success emits Loading then Success and fills the model', () async {
      final repo = FakeProductDetailsRepo();
      final cubit = ProductDetailsCubit(repo);
      final events = <ProductDetailsStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.getProductDetailsData(productId: 41, type: 'home');
      await Future<void>.delayed(Duration.zero);

      expect(repo.calls, 1);
      expect(events.first, isA<GetProductDetailsDataLoadingState>());
      expect(events.last, isA<GetProductDetailsDataSuccessState>());
      expect(cubit.product?.id, 41);
      expect(cubit.relatedProducts.single.id, 51);
      await sub.cancel();
      await cubit.close();
    });

    test('failure emits Loading then Error', () async {
      final repo = FakeProductDetailsRepo()..shouldFail = true;
      final cubit = ProductDetailsCubit(repo);
      final events = <ProductDetailsStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.getProductDetailsData(productId: 41, type: 'home');
      await Future<void>.delayed(Duration.zero);

      expect(events.first, isA<GetProductDetailsDataLoadingState>());
      expect(events.last, isA<GetProductDetailsDataErrorState>());
      expect(cubit.product, isNull);
      await sub.cancel();
      await cubit.close();
    });
    test(
      'a status:false response is an error with the server message',
      () async {
        final cubit = ProductDetailsCubit(_StatusFalseRepo());

        await cubit.getProductDetailsData(productId: 41, type: 'home');

        expect(cubit.state, isA<GetProductDetailsDataErrorState>());
        expect((cubit.state as GetProductDetailsDataErrorState).error, 'gone');
        expect(cubit.product, isNull);
        await cubit.close();
      },
    );

    test('a failed reload keeps the product already shown', () async {
      final repo = FakeProductDetailsRepo();
      final cubit = ProductDetailsCubit(repo);
      await cubit.getProductDetailsData(productId: 41, type: 'home');

      repo.shouldFail = true;
      await cubit.refresh();

      expect(cubit.state, isA<GetProductDetailsDataErrorState>());
      expect(cubit.product?.id, 41);
      expect(repo.calls, 2);
      await cubit.close();
    });

    test('rateProduct sends the request and reloads on success', () async {
      final repo = FakeProductDetailsRepo();
      final cubit = ProductDetailsCubit(repo);
      await cubit.getProductDetailsData(productId: 41, type: 'home');
      final events = <ProductDetailsStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.rateProduct(rate: 4, comment: 'good');
      await Future<void>.delayed(Duration.zero);

      final sent = repo.lastRateRequest!;
      expect(sent.toJson(), {'product_id': 41, 'rate': 4, 'commenet': 'good'});
      expect(events[0], isA<RateProductLoadingState>());
      expect((events[1] as RateProductSuccessState).message, 'thanks');
      expect(repo.calls, 2); // initial load + refresh
      await sub.cancel();
      await cubit.close();
    });

    test('rateProduct failure emits an error and does not reload', () async {
      final repo = FakeProductDetailsRepo()..failRate = true;
      final cubit = ProductDetailsCubit(repo);
      await cubit.getProductDetailsData(productId: 41, type: 'home');

      await cubit.rateProduct(rate: 4, comment: '');

      expect(cubit.state, isA<RateProductErrorState>());
      expect(repo.calls, 1);
      await cubit.close();
    });

    test('rateProduct before any load does nothing', () async {
      final repo = FakeProductDetailsRepo();
      final cubit = ProductDetailsCubit(repo);

      await cubit.rateProduct(rate: 4, comment: '');

      expect(repo.lastRateRequest, isNull);
      expect(cubit.state, isA<ProductDetailsInitialState>());
      await cubit.close();
    });

    test('pauseAd updates the loaded product locally', () async {
      final repo = FakeProductDetailsRepo();
      final cubit = ProductDetailsCubit(repo);
      await cubit.getProductDetailsData(productId: 41, type: 'home');

      await cubit.pauseAd(adId: 41);

      expect(repo.pauseCalls, ['pause:41']);
      final state = cubit.state as PauseResumeAdSuccessState;
      expect(state.isPaused, isTrue);
      expect(state.message, 'done');
      expect(cubit.product?.isPaused, isTrue);
      expect(repo.calls, 1); // no reload needed
      await cubit.close();
    });

    test(
      'resumeAd without is_paused in the response assumes resumed',
      () async {
        final repo = FakeProductDetailsRepo()..pausedInResponse = null;
        final cubit = ProductDetailsCubit(repo);
        await cubit.getProductDetailsData(productId: 41, type: 'home');

        await cubit.resumeAd(adId: 41);

        expect(repo.pauseCalls, ['resume:41']);
        expect((cubit.state as PauseResumeAdSuccessState).isPaused, isFalse);
        expect(cubit.product?.isPaused, isFalse);
        await cubit.close();
      },
    );

    test('pause failure emits an error', () async {
      final repo = FakeProductDetailsRepo()..failPause = true;
      final cubit = ProductDetailsCubit(repo);

      await cubit.pauseAd(adId: 41);

      expect(cubit.state, isA<PauseResumeAdErrorState>());
      await cubit.close();
    });
  });

  group('isFeatured', () {
    test('accepts int and stringy featured values', () {
      expect(isFeatured(3), isTrue);
      expect(isFeatured('3'), isTrue);
      expect(isFeatured(1), isFalse);
      expect(isFeatured(null), isFalse);
    });
  });
}
