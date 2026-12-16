import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/app_services/local_services/session_manager.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_cubit.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_states.dart';
import 'package:by3ly/features/fav/data/models/fav_model.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_states.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/compare/compare_cubit_test.dart' show FakeCompareRepos;
import '../features/fav/fav_cubit_test.dart' show FakeFavRepos;
import 'helpers/core_test_harness.dart';

/// Holds `getFavData` until [release] is called.
class _GatedFavRepos extends FakeFavRepos {
  final Completer<void> _gate = Completer<void>();
  void release() => _gate.complete();

  @override
  Future<Either<Failure, FavDataModel>> getFavData() async {
    await _gate.future;
    return super.getFavData();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    installSecureStorageMock();
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    CacheTokenManger.userToken = 'token';
    addTearDown(() => CacheTokenManger.userToken = null);
  });

  test('FavCubit forgets the old user on logout', () async {
    final cubit = FavCubit(FakeFavRepos());
    addTearDown(cubit.close);
    await cubit.getFavData();
    expect(cubit.favouriteIds, {11, 22});

    await SessionManager.logout();

    expect(cubit.favouriteIds, isEmpty);
    expect(cubit.favDataModel, isNull);
    expect(cubit.state, isA<FavInitState>());
  });

  test('a fav request started before logout is dropped', () async {
    final repo = _GatedFavRepos();
    final cubit = FavCubit(repo);
    addTearDown(cubit.close);

    final pending = cubit.getFavData();
    await SessionManager.logout();
    repo.release();
    await pending;

    expect(cubit.favouriteIds, isEmpty);
    expect(cubit.state, isA<FavInitState>());
  });

  test('CompareCubit empties its basket on logout', () async {
    final cubit = CompareCubit(FakeCompareRepos());
    addTearDown(cubit.close);
    cubit.toggleBasket(1);

    await SessionManager.logout();

    expect(cubit.basketIds, isEmpty);
    expect(cubit.state, isA<CompareInitial>());
  });

  test('a closed cubit stops listening', () async {
    final cubit = FavCubit(FakeFavRepos());
    await cubit.close();
    // Would throw "Cannot emit new states after calling close" otherwise.
    await SessionManager.logout();
  });
}
