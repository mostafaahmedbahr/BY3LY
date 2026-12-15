import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/compare/data/repos/compare_repos_imple.dart';
import 'package:by3ly/features/productDetails/data/models/add_product_to_compare_model.dart';
import 'package:by3ly/features/productDetails/data/models/pause_resume_ad_model.dart';
import 'package:by3ly/features/productDetails/data/models/product_details_model.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeApiService implements ApiService {
  FakeApiService(this.respond);

  /// Builds the response body, or throws to simulate a network error.
  final dynamic Function(dynamic data) respond;
  final List<dynamic> sent = [];

  @override
  Future<Response> postData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool isMultipart = false,
  }) async {
    sent.add(data);
    return Response(requestOptions: RequestOptions(), data: respond(data));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProductDetailsRepo implements ProductDetailsRepo {
  final List<int> requested = [];
  Set<int> missing = {};

  @override
  Future<Either<Failure, ProductDetailsModel>> getProductDetailsData({
    required int productId,
    required String type,
  }) async {
    requested.add(productId);
    if (missing.contains(productId)) return Left(ServerFailure('gone'));
    return Right(
      ProductDetailsModel.fromJson({
        'status': true,
        'data': {
          'product': {
            'id': productId,
            'name': 'Fallback $productId',
            'desc': 'Description of $productId',
            'price': '1000',
            'rate': 4,
            'reviews_count': 12,
            'seller': {'id': 9, 'name': 'Seller', 'rating': 5},
          },
        },
      }),
    );
  }

  @override
  Future<Either<Failure, AddProductToCompareModel>> addProductToCompare({
    required int productId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, GeneralModel>> rateProduct({
    required int productId,
    required int rate,
    required String commenet,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PauseAdResumeAdModel>> pauseAd({required int adId}) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, PauseAdResumeAdModel>> resumeAd({required int adId}) =>
      throw UnimplementedError();
}

Map<String, dynamic> _compareBody(List<int> ids) => {
  'status': true,
  'data': {
    'products': [
      for (final id in ids) {'id': id, 'name': 'Compare $id'},
    ],
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeProductDetailsRepo details;
  setUp(() => details = FakeProductDetailsRepo());

  List<int?> idsOf(Either<Failure, List<dynamic>> result) =>
      result.fold((f) => fail('unexpected failure: ${f.errMessage}'), (ps) {
        return [for (final p in ps) p.id as int?];
      });

  test('uses the compare endpoint, in basket order', () async {
    final api = FakeApiService((_) => _compareBody([2, 1]));
    final repo = CompareReposImpl(api, details);

    final result = await repo.compareProducts(productIds: [1, 2]);

    expect(idsOf(result), [1, 2]);
    expect(api.sent.single, {
      'product_ids': [1, 2],
    });
    expect(details.requested, isEmpty);
  });

  test('falls back to details when the endpoint throws', () async {
    final api = FakeApiService((_) => throw Exception('offline'));
    final repo = CompareReposImpl(api, details);

    final result = await repo.compareProducts(productIds: [11, 12]);

    expect(idsOf(result), [11, 12]);
    expect(details.requested, [11, 12]);
    final first = result.getOrElse(() => const []).first;
    expect(first.name, 'Fallback 11');
    expect(first.rate, '4');
    expect(first.seller?.name, 'Seller');
  });

  test('falls back to details when a product is missing', () async {
    final api = FakeApiService((_) => _compareBody([11]));
    final repo = CompareReposImpl(api, details);

    final result = await repo.compareProducts(productIds: [11, 12]);

    expect(idsOf(result), [11, 12]);
    expect(details.requested, [11, 12]);
  });

  test('falls back when status is false', () async {
    final api = FakeApiService((_) => {'status': false, 'message': 'nope'});
    final repo = CompareReposImpl(api, details);

    final result = await repo.compareProducts(productIds: [1, 2]);

    expect(idsOf(result), [1, 2]);
  });

  test('fails with the endpoint message when the fallback fails too', () async {
    details.missing = {2};
    final api = FakeApiService((_) => {'status': false, 'message': 'nope'});
    final repo = CompareReposImpl(api, details);

    final result = await repo.compareProducts(productIds: [1, 2]);

    expect(result.isLeft(), isTrue);
    result.fold((f) => expect(f.errMessage, 'nope'), (_) {});
  });
}
