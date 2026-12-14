import 'dart:async';

import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/allCategories/data/models/all_categories_model.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_cubit.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_states.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory fake repo with configurable outcome and call counting.
class FakeAllCategoriesRepo implements AllCategoriesRepo {
  int calls = 0;
  bool shouldFail = false;
  bool statusFalse = false;

  /// When set, requests wait for it before answering.
  Completer<void>? gate;

  static const sampleCategories = [
    MainCategory(id: 1, name: 'عقارات', image: 'img1.jpg'),
    MainCategory(
      id: 2,
      name: 'عربيات',
      image: 'img2.jpg',
      subCategories: [
        SubCategoryPreview(id: 11, name: 'ملاكي', productsCount: 5),
      ],
    ),
    MainCategory(id: 3, name: 'موبايلات', image: 'img3.jpg'),
  ];

  @override
  Future<Either<Failure, AllCategoriesModel>> getAllCategories() async {
    calls++;
    await (gate?.future ??
        Future<void>.delayed(const Duration(milliseconds: 40)));
    if (shouldFail) return Left(ServerFailure('fetch failed'));
    if (statusFalse) {
      return const Right(AllCategoriesModel(status: false, message: 'nope'));
    }
    return Right(
      AllCategoriesModel.fromJson(
        const AllCategoriesModel(
          status: true,
          message: 'ok',
          categories: sampleCategories,
        ).toJson(),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The cubit keeps a static session-wide cache — reset it per test.
  setUp(AllCategoriesCubit.clearCache);

  group('AllCategoriesModel', () {
    test('parses lenient types and the nested data object', () {
      final model = AllCategoriesModel.fromJson({
        'status': '1',
        'message': 'ok',
        'data': {
          'categories': [
            {
              'id': '7',
              'name': 'X',
              'is_available': '0',
              'subCategories': [
                {'id': 8, 'products_count': '3', 'is_available': true},
                'not an object',
              ],
            },
            {'id': 9},
          ],
        },
      });

      expect(model.status, isTrue);
      expect(model.categories, hasLength(2));
      final first = model.categories.first;
      expect(first.id, 7);
      expect(first.isAvailable, isFalse);
      expect(first.subCategories, hasLength(1));
      expect(first.subCategories.single.productsCount, 3);
      expect(first.subCategories.single.isAvailable, isTrue);
      // A missing `is_available` keeps the section available.
      expect(model.categories.last.isAvailable, isTrue);
      expect(model.categories.last.subCategories, isEmpty);
    });

    test('missing data gives an empty list', () {
      final model = AllCategoriesModel.fromJson({'status': true});
      expect(model.categories, isEmpty);
    });
  });

  test('initial state is AllCategoriesInitState', () {
    final cubit = AllCategoriesCubit(FakeAllCategoriesRepo());
    expect(cubit.state, isA<AllCategoriesInitState>());
    cubit.close();
  });

  test('fetch success populates the list, caches and emits Success', () async {
    final repo = FakeAllCategoriesRepo();
    final cubit = AllCategoriesCubit(repo);

    await cubit.getAllCategories();

    expect(repo.calls, 1);
    expect(cubit.state, isA<GetAllCategoriesSuccess>());
    expect((cubit.state as GetAllCategoriesSuccess).categories, hasLength(3));
    expect(cubit.categories, hasLength(3));
    expect(AllCategoriesCubit.cachedCategories, hasLength(3));
    await cubit.close();
  });

  test('second fetch is served from cache — no extra network call', () async {
    final repo = FakeAllCategoriesRepo();
    final first = AllCategoriesCubit(repo);
    await first.getAllCategories();
    await first.close();

    final second = AllCategoriesCubit(repo);
    await second.getAllCategories();

    expect(repo.calls, 1); // served from cache
    expect(second.categories, hasLength(3));
    expect(second.state, isA<GetAllCategoriesSuccess>());
    await second.close();
  });

  test('forceRefresh bypasses the cache and refetches', () async {
    final repo = FakeAllCategoriesRepo();
    final first = AllCategoriesCubit(repo);
    await first.getAllCategories();
    await first.close();

    final second = AllCategoriesCubit(repo);
    await second.getAllCategories(forceRefresh: true);

    expect(repo.calls, 2);
    await second.close();
  });

  test('failure emits GetAllCategoriesError', () async {
    final repo = FakeAllCategoriesRepo()..shouldFail = true;
    final cubit = AllCategoriesCubit(repo);

    await cubit.getAllCategories();

    expect(cubit.state, isA<GetAllCategoriesError>());
    expect((cubit.state as GetAllCategoriesError).message, 'fetch failed');
    expect(cubit.categories, isEmpty);
    expect(AllCategoriesCubit.cachedCategories, isNull);
    await cubit.close();
  });

  test('status false is an error and is not cached', () async {
    final repo = FakeAllCategoriesRepo()..statusFalse = true;
    final cubit = AllCategoriesCubit(repo);

    await cubit.getAllCategories();

    expect(cubit.state, isA<GetAllCategoriesError>());
    expect((cubit.state as GetAllCategoriesError).message, 'nope');
    expect(AllCategoriesCubit.cachedCategories, isNull);
    await cubit.close();
  });

  test('concurrent calls share a single in-flight request', () async {
    final repo = FakeAllCategoriesRepo();
    final cubit = AllCategoriesCubit(repo);

    await Future.wait([cubit.getAllCategories(), cubit.getAllCategories()]);

    expect(repo.calls, 1); // joined the in-flight request
    expect(cubit.state, isA<GetAllCategoriesSuccess>());
    await cubit.close();
  });

  test('closing the cubit mid-request does not throw', () async {
    final repo = FakeAllCategoriesRepo()..gate = Completer<void>();
    final cubit = AllCategoriesCubit(repo);

    final pending = cubit.getAllCategories();
    await cubit.close();
    repo.gate!.complete();

    await expectLater(pending, completes);
  });

  test('a response requested before clearCache is not cached', () async {
    final repo = FakeAllCategoriesRepo()..gate = Completer<void>();
    final cubit = AllCategoriesCubit(repo);

    final pending = cubit.getAllCategories();
    AllCategoriesCubit.clearCache(); // e.g. the language changed
    repo.gate!.complete();
    await pending;

    expect(cubit.state, isA<GetAllCategoriesSuccess>());
    expect(AllCategoriesCubit.cachedCategories, isNull);
    await cubit.close();
  });
}
