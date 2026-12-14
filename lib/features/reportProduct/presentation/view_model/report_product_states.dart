import 'report_reason.dart';

abstract class ReportProductStates {}

class ReportProductInitialState extends ReportProductStates {
  @override
  String toString() => 'ReportProductInitialState';
}

class ReportReasonsLoadingState extends ReportProductStates {
  ReportReasonsLoadingState(this.flow);
  final ReportFlow flow;

  @override
  String toString() => 'ReportReasonsLoadingState(flow: $flow)';
}

class ReportReasonsSuccessState extends ReportProductStates {
  ReportReasonsSuccessState(this.flow);
  final ReportFlow flow;

  @override
  String toString() => 'ReportReasonsSuccessState(flow: $flow)';
}

class ReportReasonsErrorState extends ReportProductStates {
  ReportReasonsErrorState(this.flow, this.error);
  final ReportFlow flow;
  final String error;

  @override
  String toString() => 'ReportReasonsErrorState(flow: $flow, error: $error)';
}
