import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/report_product_repos/report_product_repos.dart';
import 'report_form_states.dart';
import 'report_reason.dart';

/// Screen-scoped report form: the picked reason, the notes and the submit.
///
/// The flow follows the ids: seller + product → ad report, otherwise a
/// general complaint.
class ReportFormCubit extends Cubit<ReportFormStates> {
  ReportFormCubit(this.repos, {this.sellerId, this.productId})
    : super(ReportFormInitialState());

  final ReportProductsRepos repos;
  final int? sellerId;
  final int? productId;

  final TextEditingController notesController = TextEditingController();
  String? selectedReasonId;

  ReportFlow get flow => (sellerId != null && productId != null)
      ? ReportFlow.ad
      : ReportFlow.complaint;

  bool get isSubmitting => state is ReportFormSubmittingState;

  void selectReason(String id) {
    selectedReasonId = id;
    emit(ReportFormReasonChangedState());
  }

  /// Sends the report. Emits [ReportFormMissingReasonState] when no reason
  /// is picked; on success the form is cleared.
  Future<void> submit() async {
    if (isSubmitting) return;
    final reasonId = selectedReasonId;
    if (reasonId == null) return emit(ReportFormMissingReasonState());

    emit(ReportFormSubmittingState());
    final result = await _send(reasonId, notesController.text.trim());
    if (isClosed) return;
    result.fold(
      (error) {
        logWarning('ReportFormCubit $flow failed: $error');
        emit(ReportFormErrorState(error));
      },
      (message) {
        selectedReasonId = null;
        notesController.clear();
        emit(ReportFormSuccessState(message));
      },
    );
  }

  /// Left: the error to show. Right: the server's success message.
  Future<Either<String, String?>> _send(String reasonId, String notes) async {
    switch (flow) {
      case ReportFlow.ad:
        final result = await repos.reportAd(
          sellerId: sellerId!,
          productId: productId!,
          reason: reasonId,
          description: notes,
        );
        return result.fold(
          (failure) => left(failure.errMessage),
          (model) => model.status == true
              ? right(model.message)
              : left(model.message ?? LocaleKeys.errorUnexpected.tr()),
        );
      case ReportFlow.complaint:
        final result = await repos.addComplaint(
          sellerId: sellerId,
          productId: productId,
          message: notes,
          complaintId: int.parse(reasonId),
        );
        return result.fold(
          (failure) => left(failure.errMessage),
          (model) => model.status == false
              ? left(model.message ?? LocaleKeys.errorUnexpected.tr())
              : right(model.message),
        );
    }
  }

  @override
  Future<void> close() {
    notesController.dispose();
    return super.close();
  }
}
