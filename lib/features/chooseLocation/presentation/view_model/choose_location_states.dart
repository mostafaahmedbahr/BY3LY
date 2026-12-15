import '../../data/models/choose_location_model.dart';

// States are not `const` on purpose: a const instance is identical to the
// previous one, and Cubit.emit drops a state equal to the current state.
sealed class ChooseLocationStates {}

final class ChooseLocationInitial extends ChooseLocationStates {}

final class CitiesLoading extends ChooseLocationStates {}

final class CitiesLoaded extends ChooseLocationStates {}

final class CitiesLoadFailed extends ChooseLocationStates {
  CitiesLoadFailed(this.message);
  final String message;
}

/// The chosen governorate or center changed.
final class LocationSelectionChanged extends ChooseLocationStates {}

final class SaveLocationLoading extends ChooseLocationStates {}

final class SaveLocationSuccess extends ChooseLocationStates {
  SaveLocationSuccess(this.response);
  final ChooseLocationModel response;
}

final class SaveLocationFailure extends ChooseLocationStates {
  SaveLocationFailure(this.message);
  final String message;
}
