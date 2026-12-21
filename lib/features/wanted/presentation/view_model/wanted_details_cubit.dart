import 'package:by3ly/core/app_services/local_services/wanted_changes.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/wanted_model.dart';
import '../../data/repos/wanted_repo.dart';
import 'wanted_details_states.dart';

/// One wanted request, and deleting it when it belongs to the user.
class WantedDetailsCubit extends Cubit<WantedDetailsStates> {
  WantedDetailsCubit(this._repo, {required this.wantedId})
    : super(const WantedDetailsLoading());

  final WantedRepo _repo;
  final int wantedId;

  /// Null until loaded.
  WantedModel? wanted;

  Future<void> fetch() async {
    emit(const WantedDetailsLoading());
    final result = await _repo.getWantedDetails(wantedId: wantedId);
    if (isClosed) return;
    result.fold((failure) => emit(WantedDetailsError(failure.errMessage)), (
      data,
    ) {
      if (data.status != true || data.wanted == null) {
        emit(
          WantedDetailsError(data.message ?? LocaleKeys.errorUnexpected.tr()),
        );
        return;
      }
      wanted = data.wanted;
      emit(const WantedDetailsSuccess());
    });
  }

  Future<void> delete() async {
    if (state is DeleteWantedLoading) return;
    emit(const DeleteWantedLoading());
    final result = await _repo.deleteWanted(wantedId: wantedId);
    // Notified even if the page was closed meanwhile: the lists changed.
    final deleted = result.fold((_) => false, (data) => data.status == true);
    if (deleted) WantedChanges.notify();
    if (isClosed) return;
    result.fold((failure) => _failDelete(failure.errMessage), (data) {
      if (!deleted) return _failDelete(data.message);
      emit(DeleteWantedSuccess(data.message));
    });
  }

  void _failDelete(String? message) {
    final error = message ?? LocaleKeys.errorUnexpected.tr();
    logWarning('WantedDetailsCubit delete($wantedId) failed: $error');
    emit(DeleteWantedError(error));
  }
}
