import 'dart:async';

import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/allSubCategories/data/models/all_sub_categories_model.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_states.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory fake repo with configurable outcome and call counting.
class FakeAllSubCategoriesRepo implements AllSubCategoriesRepo {
  int calls = 0;
  bool shouldFail = false;
  bool statusFalse = false;

  /// Per-category gates: a request for that category waits for its gate.
  final Map<int, Completer<void>> gates = {};

  static const _sample = [
    SubCategory(id: 11, name: 'ملاكي', image: 'a.jpg', productsCount: 5),
    SubCategory(id: 12, name: 'مانيوال', image: 'b.jpg', productsCount: 2),
  ];

  @override
  Future<Either<Failure, AllSubCategoriesModel>> getSubCategories({
    required int categoryId,
  }) async {
    calls++;
    await (gates[categoryId]?.future ??
        Future<void>.delayed(const Duration(milliseconds: 40)));
    if (shouldFail) return Left(ServerFailure('fetch failed for $categoryId'));
    if (statusFalse) {
      return const Right(AllSubCategoriesModel(status: false, message: 'nope'));
    }
    // Round-trip through JSON so the parser is exercised too. The first
    // sub-category's id encodes the category, to tell responses apart.
    final subs = [
      SubCategory(id: categoryId * 100, name: 'cat $categoryId'),
      ..._sample,
    ];
    return Right(
      AllSubCategoriesModel.fromJson(
        AllSubCategoriesModel(
          status: true,
          message: 'ok',
          subCategories: subs,
        ).toJson(),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The cubit keeps a static session-wide cache — reset it per test.
  setUp(AllSubCategoriesCubit.clearCache);

  group('AllSubCategoriesModel', () {
    test('parses lenient types and the nested data object', () {
      final model = AllSubCategoriesModel.fromJson({
        'status': '1',
        'data': {
          'subCategories': [
            {
              'id': '7',
              'name': 'X',
              'products_count': '3',
              'is_available': '0',
            },
            'not an object',
            {'id': 8},
          ],
        },
      });

      expect(model.status, isTrue);
      expect(model.subCategories, hasLength(2));
      final first = model.subCategories.first;
      expect(first.id, 7);
      expect(first.productsCount, 3);
      expect(first.hasProducts, isTrue);
      expect(first.isAvailable, isFalse);
      // Missing fields: available, with no products.
      final last = model.subCategories.last;
      expect(last.isAvailable, isTrue);
      expect(last.productsCount, 0);
      expect(last.hasProducts, isFalse);
    });

    test('missing data gives an empty list', () {
      final model = AllSubCategoriesModel.fromJson({'status': true});
      expect(model.subCategories, isEmpty);
    });
  });

  test('initial state is AllSubCategoriesInitState', () {
    final cubit = AllSubCategoriesCubit(FakeAllSubCategoriesRepo());
    expect(cubit.state, isA<AllSubCategoriesInitState>());
    cubit.close();
  });

  test('fetch success populates the list, caches and emits Success', () async {
    final repo = FakeAllSubCategoriesRepo();
    final cubit = AllSubCategoriesCubit(repo);

    await cubit.getAllSubCategories(categoryId: 1);

    expect(repo.calls, 1);
    final state = cubit.state as GetAllSubCategoriesSuccess;
    expect(state.categoryId, 1);
    expect(state.subCategories, hasLength(3));
    expect(cubit.subCategories, hasLength(3));
    expect(AllSubCategoriesCubit.cachedFor(1), hasLength(3));
    await cubit.close();
  });

  test('second fetch on the same category is served from cache', () async {
    final repo = FakeAllSubCategoriesRepo();
    final first = AllSubCategoriesCubit(repo);
    await first.getAllSubCategories(categoryId: 1);
    await first.close();

    final second = AllSubCategoriesCubit(repo);
    await second.getAllSubCategories(categoryId: 1);

    expect(repo.calls, 1);
    expect(second.subCategories, hasLength(3));
    expect(second.state, isA<GetAllSubCategoriesSuccess>());
    await second.close();
  });

  test('an empty list is cached too', () async {
    final repo = _EmptyRepo();
    final first = AllSubCategoriesCubit(repo);
    await first.getAllSubCategories(categoryId: 1);
    await first.close();

    final second = AllSubCategoriesCubit(repo);
    await second.getAllSubCategories(categoryId: 1);

    expect(repo.calls, 1);
    expect(second.subCategories, isEmpty);
    await second.close();
  });

  test('cache is per category — another category triggers a fetch', () async {
    final repo = FakeAllSubCategoriesRepo();
    final cubit = AllSubCategoriesCubit(repo);

    await cubit.getAllSubCategories(categoryId: 1);
    await cubit.getAllSubCategories(categoryId: 2);

    expect(repo.calls, 2);
    expect(cubit.subCategories.first.id, 200);
    await cubit.close();
  });

  test('forceRefresh bypasses the cache', () async {
    final repo = FakeAllSubCategoriesRepo();
    final first = AllSubCategoriesCubit(repo);
    await first.getAllSubCategories(categoryId: 1);
    await first.close();

    final second = AllSubCategoriesCubit(repo);
    await second.getAllSubCategories(categoryId: 1, forceRefresh: true);

    expect(repo.calls, 2);
    await second.close();
  });

  test('failure emits an error and keeps the list empty', () async {
    final repo = FakeAllSubCategoriesRepo()..shouldFail = true;
    final cubit = AllSubCategoriesCubit(repo);

    await cubit.getAllSubCategories(categoryId: 1);

    final state = cubit.state as GetAllSubCategoriesError;
    expect(state.message, 'fetch failed for 1');
    expect(cubit.subCategories, isEmpty);
    expect(AllSubCategoriesCubit.cachedFor(1), isNull);
    await cubit.close();
  });

  test('status false is an error and is not cached', () async {
    final repo = FakeAllSubCategoriesRepo()..statusFalse = true;
    final cubit = AllSubCategoriesCubit(repo);

    await cubit.getAllSubCategories(categoryId: 1);

    expect((cubit.state as GetAllSubCategoriesError).message, 'nope');
    expect(AllSubCategoriesCubit.cachedFor(1), isNull);
    await cubit.close();
  });

  test('concurrent calls share a single in-flight request', () async {
    final repo = FakeAllSubCategoriesRepo();
    final cubit = AllSubCategoriesCubit(repo);

    await Future.wait([
      cubit.getAllSubCategories(categoryId: 1),
      cubit.getAllSubCategories(categoryId: 1),
    ]);

    expect(repo.calls, 1);
    expect(cubit.state, isA<GetAllSubCategoriesSuccess>());
    await cubit.close();
  });

  test('a late response for an older category is dropped', () async {
    final repo = FakeAllSubCategoriesRepo();
    repo.gates[1] = Completer<void>();
    final cubit = AllSubCategoriesCubit(repo);

    final slow = cubit.getAllSubCategories(categoryId: 1);
    await cubit.getAllSubCategories(categoryId: 2);
    repo.gates[1]!.complete();
    await slow;

    final state = cubit.state as GetAllSubCategoriesSuccess;
    expect(state.categoryId, 2);
    expect(cubit.subCategories.first.id, 200);
    // The older response still fills the cache for next time.
    expect(AllSubCategoriesCubit.cachedFor(1), isNotNull);
    await cubit.close();
  });

  test('closing the cubit mid-request does not throw', () async {
    final repo = FakeAllSubCategoriesRepo();
    repo.gates[1] = Completer<void>();
    final cubit = AllSubCategoriesCubit(repo);

    final pending = cubit.getAllSubCategories(categoryId: 1);
    await cubit.close();
    repo.gates[1]!.complete();

    await expectLater(pending, completes);
  });

  test('a response requested before clearCache is not cached', () async {
    final repo = FakeAllSubCategoriesRepo();
    repo.gates[1] = Completer<void>();
    final cubit = AllSubCategoriesCubit(repo);

    final pending = cubit.getAllSubCategories(categoryId: 1);
    AllSubCategoriesCubit.clearCache(); // e.g. the language changed
    repo.gates[1]!.complete();
    await pending;

    expect(cubit.state, isA<GetAllSubCategoriesSuccess>());
    expect(AllSubCategoriesCubit.cachedFor(1), isNull);
    await cubit.close();
  });
}

class _EmptyRepo implements AllSubCategoriesRepo {
  int calls = 0;

  @override
  Future<Either<Failure, AllSubCategoriesModel>> getSubCategories({
    required int categoryId,
  }) async {
    calls++;
    return const Right(AllSubCategoriesModel(status: true));
  }
}
