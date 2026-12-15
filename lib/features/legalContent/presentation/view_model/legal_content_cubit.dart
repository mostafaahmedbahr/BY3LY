import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/legal_content_model.dart';
import '../../data/repos/legal_content_repo.dart';
import 'legal_content_states.dart';

class LegalContentCubit extends Cubit<LegalContentStates> {
  LegalContentCubit(this._repo, {required this.type})
    : super(LegalContentInitial());

  static LegalContentCubit get(BuildContext context) =>
      BlocProvider.of<LegalContentCubit>(context);

  final LegalContentRepo _repo;

  /// Which legal page this cubit loads.
  final LegalContentType type;

  /// Last successfully loaded page; kept while reloading so a refresh or a
  /// failed retry never blanks the screen.
  LegalPage? page;

  Future<void> getContent() async {
    emit(LegalContentLoading());
    final result = await _repo.getLegalContent(type);
    result.fold(
      (failure) {
        logWarning('LegalContentCubit($type) failed: ${failure.errMessage}');
        emit(LegalContentError(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(LegalContentError(model.message ?? 'Something went wrong'));
          return;
        }
        page = model.data;
        emit(LegalContentSuccess());
      },
    );
  }
}
