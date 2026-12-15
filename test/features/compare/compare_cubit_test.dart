import 'dart:async';

import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/compare/data/models/compare_model.dart';
import 'package:by3ly/features/compare/data/repos/compare_repos.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_cubit.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_states.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCompareRepos implements CompareRepos {
  final List<List<int>> payloads = [];
  bool shouldFail = false;
  Completer<void>? gate;

  @override
  Future<Either<Failure, List<CompareProduct>>> compareProducts({
    required List<int> productIds,
  }) async {
    payloads.add(productIds);
    await gate?.future;
    if (shouldFail) return Left(ServerFailure('offline'));
    return Right([
      for (final id in productIds) CompareProduct(id: id, name: 'P$id'),
    ]);
  }
}

void main() {
  late FakeCompareRepos repo;
  late CompareCubit cubit;

  setUp(() {
    repo = FakeCompareRepos();
    cubit = CompareCubit(repo);
  });

  tearDown(() => cubit.close());

  group('basket', () {
    test('toggleBasket adds then removes, reporting membership', () {
      expect(cubit.toggleBasket(10), isTrue);
      expect(cubit.toggleBasket(20), isTrue);
      expect(cubit.basketIds, [10, 20]);
      expect(cubit.isBasketFull, isTrue);

      expect(cubit.toggleBasket(10), isFalse);
      expect(cubit.basketIds, [20]);
      expect(cubit.isInBasket(10), isFalse);
    });

    test('a third pick drops the oldest one', () {
      cubit
        ..toggleBasket(10)
        ..toggleBasket(20)
        ..toggleBasket(30);
      expect(cubit.basketIds, [20, 30]);
    });

    test('every change emits CompareBasketChanged with the ids', () {
      cubit.toggleBasket(10);
      final state = cubit.state as CompareBasketChanged;
      expect(state.productIds, [10]);
    });

    test('basketIds cannot be changed from outside', () {
      cubit.toggleBasket(10);
      expect(() => cubit.basketIds.add(20), throwsUnsupportedError);
    });

    test('removing an id not in the basket emits nothing', () {
      cubit.removeFromBasket(99);
      expect(cubit.state, isA<CompareInitial>());
    });
  });

  group('fetchComparison', () {
    test('does nothing until the basket is full', () async {
      cubit.toggleBasket(1);
      await cubit.fetchComparison();
      expect(repo.payloads, isEmpty);
      expect(cubit.state, isA<CompareBasketChanged>());
    });

    test('loads the basket products', () async {
      cubit
        ..toggleBasket(1)
        ..toggleBasket(2);

      final states = <CompareStates>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.fetchComparison();
      await Future<void>.delayed(Duration.zero); // Let the stream deliver.
      await sub.cancel();

      expect(repo.payloads, [
        [1, 2],
      ]);
      expect(states.first, isA<CompareLoading>());
      expect(states.last, isA<CompareLoaded>());
      expect(cubit.products.map((p) => p.id), [1, 2]);
    });

    test('failure emits CompareLoadFailed with the message', () async {
      repo.shouldFail = true;
      cubit
        ..toggleBasket(1)
        ..toggleBasket(2);
      await cubit.fetchComparison();

      expect((cubit.state as CompareLoadFailed).message, 'offline');
      expect(cubit.products, isEmpty);
    });

    test('removing a product keeps the other one loaded', () async {
      cubit
        ..toggleBasket(1)
        ..toggleBasket(2);
      await cubit.fetchComparison();
      cubit.removeFromBasket(1);

      expect(cubit.products.map((p) => p.id), [2]);
    });

    test('clearBasket drops the loaded products', () async {
      cubit
        ..toggleBasket(1)
        ..toggleBasket(2);
      await cubit.fetchComparison();
      cubit.clearBasket();

      expect(cubit.basketIds, isEmpty);
      expect(cubit.products, isEmpty);
    });

    test(
      'a load still running when the basket is cleared is ignored',
      () async {
        repo.gate = Completer<void>();
        cubit
          ..toggleBasket(1)
          ..toggleBasket(2);
        final pending = cubit.fetchComparison();
        cubit.clearBasket();
        repo.gate!.complete();
        await pending;

        expect(cubit.state, isA<CompareBasketChanged>());
        expect(cubit.products, isEmpty);
      },
    );
  });
}
