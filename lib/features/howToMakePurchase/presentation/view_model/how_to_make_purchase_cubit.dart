import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/how_to_make_purchase_model.dart';
import '../../data/repos/how_to_make_purchase_repo.dart';
import 'how_to_make_purchase_states.dart';

class HowToMakePurchaseCubit extends Cubit<HowToMakePurchaseStates> {
  HowToMakePurchaseCubit(this._repo) : super(HowToMakePurchaseInitial());

  final HowToMakePurchaseRepo _repo;

  /// Last successfully loaded instructions; kept while reloading so a retry
  /// never blanks the page.
  PurchaseInstructions? instructions;

  Future<void> getInstructions() async {
    emit(HowToMakePurchaseLoading());
    final result = await _repo.getInstructions();
    result.fold(
      (failure) {
        logWarning('HowToMakePurchaseCubit failed: ${failure.errMessage}');
        emit(HowToMakePurchaseError(failure.errMessage));
      },
      (model) {
        if (model.status != true) {
          emit(
            HowToMakePurchaseError(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        instructions = model.data;
        emit(HowToMakePurchaseSuccess());
      },
    );
  }
}
