import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cities_centers_model.dart';
import '../../data/repos/choose_location_repos.dart';
import 'choose_location_states.dart';

/// Governorates/centers list plus the user's pick on the choose-location
/// screen. The app-wide instance (see `my_app.dart`) only serves [cities] to
/// the add-ad and products-filter dropdowns.
class ChooseLocationCubit extends Cubit<ChooseLocationStates> {
  ChooseLocationCubit(this._repo) : super(ChooseLocationInitial());

  static ChooseLocationCubit get(BuildContext context) =>
      BlocProvider.of<ChooseLocationCubit>(context);

  final ChooseLocationRepos _repo;

  List<CityModel> _cities = const [];
  CityModel? _selectedCity;
  CenterModel? _selectedCenter;
  Future<void>? _pendingCities;

  List<CityModel> get cities => _cities;
  CityModel? get selectedCity => _selectedCity;
  CenterModel? get selectedCenter => _selectedCenter;

  /// Centers of the chosen governorate; empty until one is chosen.
  List<CenterModel> get centers => _selectedCity?.centers ?? const [];

  bool get canSubmit => _selectedCity != null && _selectedCenter != null;
  bool get isSaving => state is SaveLocationLoading;

  /// Fetches the governorates. Calls made while a fetch is running share it.
  /// The current list stays visible until the new one arrives (a language
  /// change refetches it), and the selection is kept by id.
  Future<void> loadCities() {
    return _pendingCities ??= _fetchCities().whenComplete(
      () => _pendingCities = null,
    );
  }

  Future<void> _fetchCities() async {
    emit(CitiesLoading());
    final result = await _repo.getCities();
    if (isClosed) return;
    result.fold((failure) => emit(CitiesLoadFailed(failure.errMessage)), (
      response,
    ) {
      if (!response.isSuccess) {
        emit(CitiesLoadFailed(_messageOr(response.message)));
        return;
      }
      _cities = response.cities;
      _selectedCity = _cities.byId(_selectedCity?.id);
      _selectedCenter = _selectedCity?.centers.byId(_selectedCenter?.id);
      emit(CitiesLoaded());
    });
  }

  void selectCity(CityModel city) {
    if (city.id == _selectedCity?.id) return;
    _selectedCity = city;
    _selectedCenter = null;
    emit(LocationSelectionChanged());
  }

  void selectCenter(CenterModel center) {
    if (center.id == _selectedCenter?.id) return;
    _selectedCenter = center;
    emit(LocationSelectionChanged());
  }

  /// Clears the governorate, and with it the center.
  void clearCity() {
    _selectedCity = null;
    _selectedCenter = null;
    emit(LocationSelectionChanged());
  }

  void clearCenter() {
    _selectedCenter = null;
    emit(LocationSelectionChanged());
  }

  /// Saves the chosen governorate and center. Does nothing until both are
  /// chosen, or while a save is running.
  Future<void> saveLocation() async {
    final city = _selectedCity;
    final center = _selectedCenter;
    if (city == null || center == null || isSaving) return;

    emit(SaveLocationLoading());
    final result = await _repo.saveLocation(
      cityId: city.id,
      centerId: center.id,
    );
    if (isClosed) return;
    result.fold((failure) => emit(SaveLocationFailure(failure.errMessage)), (
      response,
    ) {
      emit(
        response.isSuccess
            ? SaveLocationSuccess(response)
            : SaveLocationFailure(_messageOr(response.message)),
      );
    });
  }

  String _messageOr(String? message) =>
      (message == null || message.trim().isEmpty)
      ? LocaleKeys.errorUnexpected.tr()
      : message;
}
