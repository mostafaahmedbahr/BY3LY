import 'dart:async';

import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/chooseLocation/data/models/choose_location_model.dart';
import 'package:by3ly/features/chooseLocation/data/models/cities_centers_model.dart';
import 'package:by3ly/features/chooseLocation/data/repos/choose_location_repos.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_states.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

final _citiesJson = {
  'status': true,
  'message': 'ok',
  'data': {
    'cities': [
      {
        'id': 1,
        'name': 'القاهرة',
        'centers': [
          {'id': 11, 'name': 'مدينة نصر'},
          {'id': 12, 'name': 'المعادي'},
        ],
      },
      {
        'id': 2,
        'name': 'الجيزة',
        'centers': [
          {'id': 21, 'name': 'الدقي'},
        ],
      },
      {'id': 3, 'name': 'إسكندرية', 'centers': <Map<String, dynamic>>[]},
    ],
  },
};

/// In-memory fake repo with call counting and configurable outcomes.
class FakeChooseLocationRepos implements ChooseLocationRepos {
  int getCalls = 0;
  int postCalls = 0;
  bool fetchShouldFail = false;
  bool postShouldFail = false;
  ({int cityId, int centerId})? lastSaved;
  Completer<void>? fetchGate;
  AllCitiesAndCentersModel response = AllCitiesAndCentersModel.fromJson(
    _citiesJson,
  );

  @override
  Future<Either<Failure, AllCitiesAndCentersModel>> getCities() async {
    getCalls++;
    await fetchGate?.future;
    if (fetchShouldFail) return Left(ServerFailure('offline'));
    return Right(response);
  }

  @override
  Future<Either<Failure, ChooseLocationModel>> saveLocation({
    required int cityId,
    required int centerId,
  }) async {
    postCalls++;
    lastSaved = (cityId: cityId, centerId: centerId);
    if (postShouldFail) return Left(ServerFailure('save failed'));
    return const Right(
      ChooseLocationModel(status: true, number: 1, message: 'تم الحفظ'),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('models', () {
    test('parse lenient ids and skip malformed entries', () {
      final model = AllCitiesAndCentersModel.fromJson({
        'status': 1,
        'data': {
          'cities': [
            {
              'id': '4',
              'name': 'أسوان',
              'centers': [
                {'id': 4.0, 'name': 'إدفو'},
                'garbage',
              ],
            },
            null,
          ],
        },
      });
      expect(model.isSuccess, isTrue);
      expect(model.cities.single.id, 4);
      expect(model.cities.single.centers.single.id, 4);
    });

    test('empty data sent as a list does not throw', () {
      final model = AllCitiesAndCentersModel.fromJson({
        'status': true,
        'data': <dynamic>[],
      });
      expect(model.cities, isEmpty);
    });

    test('ChooseLocationModel reads string flags', () {
      final model = ChooseLocationModel.fromJson({
        'status': 'false',
        'number': '7',
      });
      expect(model.isSuccess, isFalse);
      expect(model.number, 7);
    });
  });

  group('loadCities', () {
    test('initial state is ChooseLocationInitial', () {
      final cubit = ChooseLocationCubit(FakeChooseLocationRepos());
      expect(cubit.state, isA<ChooseLocationInitial>());
      expect(cubit.centers, isEmpty);
      cubit.close();
    });

    test('success populates cities', () async {
      final repo = FakeChooseLocationRepos();
      final cubit = ChooseLocationCubit(repo);

      await cubit.loadCities();

      expect(repo.getCalls, 1);
      expect(cubit.state, isA<CitiesLoaded>());
      expect(cubit.cities.length, 3);
      expect(cubit.centers, isEmpty, reason: 'no city chosen yet');
      await cubit.close();
    });

    test('failure emits CitiesLoadFailed and keeps list empty', () async {
      final cubit = ChooseLocationCubit(
        FakeChooseLocationRepos()..fetchShouldFail = true,
      );

      await cubit.loadCities();

      expect(cubit.state, isA<CitiesLoadFailed>());
      expect((cubit.state as CitiesLoadFailed).message, 'offline');
      expect(cubit.cities, isEmpty);
      await cubit.close();
    });

    test('concurrent calls share one request', () async {
      final repo = FakeChooseLocationRepos()..fetchGate = Completer<void>();
      final cubit = ChooseLocationCubit(repo);

      final first = cubit.loadCities();
      final second = cubit.loadCities();
      repo.fetchGate!.complete();
      await Future.wait([first, second]);

      expect(repo.getCalls, 1);
      await cubit.loadCities();
      expect(repo.getCalls, 2, reason: 'a finished fetch can run again');
      await cubit.close();
    });

    test('reload keeps the list and the selection by id', () async {
      final repo = FakeChooseLocationRepos();
      final cubit = ChooseLocationCubit(repo);
      await cubit.loadCities();
      cubit.selectCity(cubit.cities.first);
      cubit.selectCenter(cubit.centers.first);

      repo.fetchGate = Completer<void>();
      final reload = cubit.loadCities();
      expect(cubit.cities.length, 3, reason: 'old list stays while loading');
      repo.response = AllCitiesAndCentersModel.fromJson({
        'status': true,
        'data': {
          'cities': [
            {
              'id': 1,
              'name': 'Cairo',
              'centers': [
                {'id': 11, 'name': 'Nasr City'},
              ],
            },
          ],
        },
      });
      repo.fetchGate!.complete();
      await reload;

      expect(cubit.selectedCity?.name, 'Cairo');
      expect(cubit.selectedCenter?.name, 'Nasr City');
      await cubit.close();
    });
  });

  group('selection', () {
    late ChooseLocationCubit cubit;

    setUp(() async {
      cubit = ChooseLocationCubit(FakeChooseLocationRepos());
      await cubit.loadCities();
    });

    tearDown(() async => cubit.close());

    CityModel city(int id) => cubit.cities.byId(id)!;

    test('selectCity exposes its centers and clears the center', () {
      cubit.selectCity(city(1));
      cubit.selectCenter(cubit.centers.first);

      cubit.selectCity(city(2));

      expect(cubit.selectedCity?.id, 2);
      expect(cubit.selectedCenter, isNull);
      expect(cubit.centers.single.name, 'الدقي');
      expect(cubit.state, isA<LocationSelectionChanged>());
    });

    test('city without centers yields an empty centers list', () {
      cubit.selectCity(city(3));
      expect(cubit.centers, isEmpty);
      expect(cubit.canSubmit, isFalse);
    });

    test('canSubmit needs both a city and a center', () {
      expect(cubit.canSubmit, isFalse);
      cubit.selectCity(city(1));
      expect(cubit.canSubmit, isFalse);
      cubit.selectCenter(cubit.centers.last);
      expect(cubit.canSubmit, isTrue);
    });

    test('consecutive selections each emit a state', () async {
      final emitted = <ChooseLocationStates>[];
      final sub = cubit.stream.listen(emitted.add);

      cubit.selectCity(city(1));
      cubit.selectCenter(cubit.centers.first);
      cubit.selectCenter(cubit.centers.last);
      await Future<void>.delayed(Duration.zero);

      expect(emitted.length, 3);
      await sub.cancel();
    });

    test('clearCity clears city and center', () {
      cubit.selectCity(city(1));
      cubit.selectCenter(cubit.centers.first);
      cubit.clearCity();
      expect(cubit.selectedCity, isNull);
      expect(cubit.selectedCenter, isNull);
      expect(cubit.centers, isEmpty);
    });

    test('clearCenter keeps the city', () {
      cubit.selectCity(city(1));
      cubit.selectCenter(cubit.centers.first);
      cubit.clearCenter();
      expect(cubit.selectedCenter, isNull);
      expect(cubit.selectedCity?.id, 1);
    });
  });

  group('saveLocation', () {
    late FakeChooseLocationRepos repo;
    late ChooseLocationCubit cubit;

    setUp(() async {
      repo = FakeChooseLocationRepos();
      cubit = ChooseLocationCubit(repo);
      await cubit.loadCities();
    });

    tearDown(() async => cubit.close());

    void pickCairoNasrCity() {
      cubit.selectCity(cubit.cities.byId(1)!);
      cubit.selectCenter(cubit.centers.byId(11)!);
    }

    test('does nothing until city and center are chosen', () async {
      await cubit.saveLocation();
      expect(repo.postCalls, 0);
      expect(cubit.state, isA<CitiesLoaded>());
    });

    test('success sends the chosen ids', () async {
      pickCairoNasrCity();

      await cubit.saveLocation();

      expect(repo.postCalls, 1);
      expect(repo.lastSaved, (cityId: 1, centerId: 11));
      expect(cubit.state, isA<SaveLocationSuccess>());
      expect((cubit.state as SaveLocationSuccess).response.message, 'تم الحفظ');
    });

    test('ignores a second tap while saving', () async {
      pickCairoNasrCity();
      final first = cubit.saveLocation();
      final second = cubit.saveLocation();
      await Future.wait([first, second]);
      expect(repo.postCalls, 1);
    });

    test('failure emits SaveLocationFailure', () async {
      repo.postShouldFail = true;
      pickCairoNasrCity();

      await cubit.saveLocation();

      expect(cubit.state, isA<SaveLocationFailure>());
      expect((cubit.state as SaveLocationFailure).message, 'save failed');
    });
  });
}
