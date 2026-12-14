import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/report_product_repos/report_product_repos.dart';
import 'report_product_states.dart';
import 'report_reason.dart';

/// App-wide cache of the report reasons of both flows.
///
/// The selection, notes and submit of one screen live in [ReportFormCubit].
class ReportProductCubit extends Cubit<ReportProductStates> {
  ReportProductCubit(this.reportProductsRepos)
    : super(ReportProductInitialState());

  static ReportProductCubit get(BuildContext context) =>
      BlocProvider.of<ReportProductCubit>(context);

  final ReportProductsRepos reportProductsRepos;

  final Map<ReportFlow, List<ReportReason>> _reasons = {};
  final Set<ReportFlow> _loading = {};

  List<ReportReason> reasonsFor(ReportFlow flow) => _reasons[flow] ?? const [];

  bool isLoading(ReportFlow flow) => _loading.contains(flow);

  /// Fetches the reasons of [flow] unless they are loaded or loading.
  void loadIfNeeded(ReportFlow flow) {
    if (reasonsFor(flow).isEmpty && !isLoading(flow)) getReasons(flow);
  }

  /// Refetches every flow already loaded (e.g. after a language change).
  void refreshLoaded() {
    for (final flow in _reasons.keys.toList()) {
      getReasons(flow);
    }
  }

  /// Loads the reasons of [flow], replacing the cached list.
  Future<void> getReasons(ReportFlow flow) async {
    _loading.add(flow);
    emit(ReportReasonsLoadingState(flow));

    final result = await _fetch(flow);
    _loading.remove(flow);
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('ReportProductCubit $flow failed: ${failure.errMessage}');
        emit(ReportReasonsErrorState(flow, failure.errMessage));
      },
      (reasons) {
        _reasons[flow] = reasons;
        emit(ReportReasonsSuccessState(flow));
      },
    );
  }

  Future<Either<Failure, List<ReportReason>>> _fetch(ReportFlow flow) async {
    return switch (flow) {
      ReportFlow.ad => (await reportProductsRepos.getReportReasons()).map(
        ReportReason.fromReportModel,
      ),
      ReportFlow.complaint =>
        (await reportProductsRepos.getComplaintsTypes()).map(
          ReportReason.fromComplaintsModel,
        ),
    };
  }
}
