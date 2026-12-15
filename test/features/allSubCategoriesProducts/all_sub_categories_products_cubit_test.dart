import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/models/all_sub_categories_products_model.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/repos/all_sub_categories_products_repos.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/view_model/all_sub_categories_products_cubit.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/view_model/all_sub_categories_products_states.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory fake repo with configurable outcome, pagination and call counting.
class FakeAllSubCategoriesProductsRepos
    implements AllSubCategoriesProductsRepos {
  int calls = 0;
  bool shouldFail = false;

  /// When set, the fake emulates a backend that paginates its response.
  ProductsPagination? pagination;

  /// Extra generated products, used to exercise the local pagination fallback.
  int extraProducts = 0;

  /// Per-call delay; a list lets each call finish at a different time.
  List<int> delaysMs = const [];

  int lastRequestedPage = 0;
  int lastRequestedPerPage = 0;
  ProductsFilter? lastFilter;

  static const _products = <SubCategoryProduct>[
    SubCategoryProduct(
      id: 1,
      name: 'آيفون',
      price: '15000',
      subCategoryId: 11,
      type: 'هاتف',
    ),
    SubCategoryProduct(
      id: 2,
      name: 'سامسونج',
      price: '8000',
      subCategoryId: 11,
      type: 'تابلت',
    ),
  ];

  @override
  Future<Either<Failure, AllSubCategoriesProductsModel>>
  getAllSubCategoriesProductsData({
    required int subCategoryId,
    int page = 1,
    int perPage = 10,
    ProductsFilter filter = const ProductsFilter.empty(),
  }) async {
    final delay = calls < delaysMs.length ? delaysMs[calls] : 40;
    calls++;
    lastRequestedPage = page;
    lastRequestedPerPage = perPage;
    lastFilter = filter;
    // Products returned by this call carry its filter's category, so a
    // test can tell which request a list came from.
    final tag = filter.categoryId;
    await Future<void>.delayed(Duration(milliseconds: delay));
    if (shouldFail) {
      return Left(ServerFailure('fetch failed'));
    }

    final all = [
      for (final p in _products)
        SubCategoryProduct.fromJson({...p.toJson(), 'category_id': tag}),
      for (int i = 0; i < extraProducts; i++)
        SubCategoryProduct(id: 3 + i, name: 'extra $i', categoryId: tag),
    ];
    final effectivePerPage = pagination?.perPage ?? perPage;
    final start = (page - 1) * effectivePerPage;
    final pageProducts = pagination == null
        ? all
        : all.skip(start).take(effectivePerPage).toList();
    final responsePagination = pagination == null
        ? null
        : ProductsPagination(
            currentPage: page,
            lastPage: pagination!.lastPage,
            totalPages: pagination!.totalPages,
            perPage: pagination!.perPage,
            total: pagination!.total,
          );

    return Right(
      AllSubCategoriesProductsModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'products': pageProducts.map((p) => p.toJson()).toList(),
          if (responsePagination != null)
            'pagination': responsePagination.toJson(),
        },
      }),
    );
  }
}

AllSubCategoriesProductsCubit _cubit(FakeAllSubCategoriesProductsRepos repo) =>
    AllSubCategoriesProductsCubit(repo, subCategoryId: 11);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('initial state is AllSubCategoriesProductsInitState', () {
    final cubit = _cubit(FakeAllSubCategoriesProductsRepos());
    expect(cubit.state, isA<AllSubCategoriesProductsInitState>());
    cubit.close();
  });

  test('fetch success populates the list and emits Success', () async {
    final repo = FakeAllSubCategoriesProductsRepos();
    final cubit = _cubit(repo);

    await cubit.fetch();

    expect(repo.calls, 1);
    expect(cubit.state, isA<GetAllSubCategoriesProductsSuccess>());
    expect(cubit.products.length, 2);
    expect(cubit.products.first.name, 'آيفون');
    await cubit.close();
  });

  test('refetch replaces the list — never duplicates items', () async {
    final repo = FakeAllSubCategoriesProductsRepos();
    final cubit = _cubit(repo);

    await cubit.fetch();
    await cubit.fetch();

    expect(repo.calls, 2);
    expect(cubit.products.length, 2);
    await cubit.close();
  });

  test('failure emits GetAllSubCategoriesProductsError', () async {
    final repo = FakeAllSubCategoriesProductsRepos()..shouldFail = true;
    final cubit = _cubit(repo);

    await cubit.fetch();

    expect(cubit.state, isA<GetAllSubCategoriesProductsError>());
    expect(cubit.products, isEmpty);
    await cubit.close();
  });

  test('status false emits an error with the API message', () async {
    final cubit = AllSubCategoriesProductsCubit(
      _StatusFalseRepo(),
      subCategoryId: 11,
    );

    await cubit.fetch();

    final state = cubit.state;
    expect(state, isA<GetAllSubCategoriesProductsError>());
    expect((state as GetAllSubCategoriesProductsError).message, 'nope');
    await cubit.close();
  });

  test('server pagination appends pages and stops at the last page', () async {
    final repo = FakeAllSubCategoriesProductsRepos()
      ..extraProducts = 1
      ..pagination = const ProductsPagination(
        currentPage: 1,
        lastPage: 2,
        perPage: 2,
        total: 3,
      );
    final cubit = _cubit(repo);

    await cubit.fetch();
    expect(repo.lastRequestedPage, 1);
    expect(cubit.products.map((p) => p.id), [1, 2]);
    expect(cubit.lastPage, 2);
    expect(cubit.hasMore, isTrue);

    await cubit.loadMore();
    expect(repo.lastRequestedPage, 2);
    expect(cubit.products.map((p) => p.id), [1, 2, 3]);
    expect(cubit.hasMore, isFalse);

    await cubit.loadMore();
    expect(repo.calls, 2);
    await cubit.close();
  });

  test('total_pages from the API enables loadMore', () async {
    final repo = FakeAllSubCategoriesProductsRepos()
      ..extraProducts = 1
      ..pagination = const ProductsPagination(
        currentPage: 1,
        totalPages: 2,
        perPage: 2,
        total: 3,
      );
    final cubit = _cubit(repo);

    await cubit.fetch();
    expect(cubit.lastPage, 2);
    expect(cubit.hasMore, isTrue);

    await cubit.loadMore();
    expect(cubit.products.length, 3);
    expect(cubit.hasMore, isFalse);
    await cubit.close();
  });

  test('only total + per_page still derives the last page', () {
    const pagination = ProductsPagination(perPage: 10, total: 25);
    expect(pagination.lastPageOr(1), 3);
    expect(const ProductsPagination().lastPageOr(4), 4);
  });

  test(
    'load-more failure keeps loaded products and emits pagination error',
    () async {
      final repo = FakeAllSubCategoriesProductsRepos()
        ..pagination = const ProductsPagination(
          currentPage: 1,
          lastPage: 2,
          perPage: 2,
          total: 3,
        );
      final cubit = _cubit(repo);
      await cubit.fetch();

      repo.shouldFail = true;
      await cubit.loadMore();

      expect(cubit.state, isA<GetAllSubCategoriesProductsPaginationError>());
      expect(cubit.products.map((p) => p.id), [1, 2]);
      expect(cubit.isLoadingMore, isFalse);
      await cubit.close();
    },
  );

  test('backend without pagination info is paginated locally', () async {
    final repo = FakeAllSubCategoriesProductsRepos()..extraProducts = 12;
    final cubit = _cubit(repo);

    await cubit.fetch();
    expect(repo.lastRequestedPerPage, 10);
    expect(cubit.products.length, 10);
    expect(cubit.lastPage, 2);
    expect(cubit.hasMore, isTrue);

    await cubit.loadMore();
    expect(cubit.products.length, 14);
    expect(cubit.currentPage, 2);
    expect(cubit.hasMore, isFalse);
    await cubit.close();
  });

  test('applying a filter refetches page 1 with the filter params', () async {
    final repo = FakeAllSubCategoriesProductsRepos();
    final cubit = _cubit(repo);
    await cubit.fetch();

    cubit.applyFilter(const ProductsFilter(categoryId: 5));
    expect(cubit.state, isA<GetAllSubCategoriesProductsLoading>());
    expect(cubit.products, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(repo.calls, 2);
    expect(repo.lastRequestedPage, 1);
    expect(repo.lastFilter?.categoryId, 5);
    expect(cubit.filter.categoryId, 5);
    expect(cubit.state, isA<GetAllSubCategoriesProductsSuccess>());
    await cubit.close();
  });

  test('a slow older response never replaces a newer filter result', () async {
    // First call (no filter) is slow, second (category 5) is fast.
    final repo = FakeAllSubCategoriesProductsRepos()..delaysMs = [120, 10];
    final cubit = _cubit(repo);

    final first = cubit.fetch();
    cubit.applyFilter(const ProductsFilter(categoryId: 5));
    await first;

    expect(repo.calls, 2);
    expect(cubit.products, isNotEmpty);
    expect(cubit.products.every((p) => p.categoryId == 5), isTrue);
    await cubit.close();
  });

  test('a load-more started before a filter change is dropped', () async {
    final repo = FakeAllSubCategoriesProductsRepos()
      ..extraProducts = 1
      ..pagination = const ProductsPagination(lastPage: 2, perPage: 2)
      ..delaysMs = [10, 120, 10];
    final cubit = _cubit(repo);
    await cubit.fetch();

    final more = cubit.loadMore();
    cubit.applyFilter(const ProductsFilter(categoryId: 5));
    await more;

    expect(cubit.products.map((p) => p.id), [1, 2]);
    expect(cubit.products.every((p) => p.categoryId == 5), isTrue);
    expect(cubit.state, isA<GetAllSubCategoriesProductsSuccess>());
    await cubit.close();
  });

  test('a response arriving after close is ignored', () async {
    final cubit = _cubit(FakeAllSubCategoriesProductsRepos());
    final pending = cubit.fetch();
    await cubit.close();
    await expectLater(pending, completes);
  });

  test('availableTypes lists the loaded types, sorted', () async {
    final cubit = _cubit(FakeAllSubCategoriesProductsRepos());
    await cubit.fetch();
    expect(cubit.availableTypes, ['تابلت', 'هاتف']);
    await cubit.close();
  });

  test('model reads lenient JSON types', () {
    final product = SubCategoryProduct.fromJson({
      'id': '7',
      'price': 1500,
      'city_id': '3',
      'isFavourite': 1,
      'is_urgent': 'true',
      'images': 'not a list',
      'seller': {'rating': '4.5'},
    });
    expect(product.id, 7);
    expect(product.price, '1500');
    expect(product.cityId, 3);
    expect(product.isFavourite, isTrue);
    expect(product.isUrgent, isTrue);
    expect(product.images, isEmpty);
    expect(product.seller?.rating, 4.5);
  });
}

class _StatusFalseRepo implements AllSubCategoriesProductsRepos {
  @override
  Future<Either<Failure, AllSubCategoriesProductsModel>>
  getAllSubCategoriesProductsData({
    required int subCategoryId,
    int page = 1,
    int perPage = 10,
    ProductsFilter filter = const ProductsFilter.empty(),
  }) async => const Right(
    AllSubCategoriesProductsModel(status: false, message: 'nope'),
  );
}
