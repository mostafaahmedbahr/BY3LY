import '../../data/report_product_models/report_model.dart';
import '../../data/report_product_models/report_product_model.dart';

/// Which report the screen sends.
enum ReportFlow {
  /// A specific ad (seller + product known): `reportAd` endpoint.
  ad,

  /// A general complaint (either id missing): `addComplaint` endpoint.
  complaint,
}

/// One selectable reason, whatever endpoint it came from.
class ReportReason {
  const ReportReason({required this.id, required this.label});

  final String id;
  final String label;

  /// Reasons of the ad-report flow; rows without an id are dropped.
  static List<ReportReason> fromReportModel(ReportModel model) => [
    for (final r in model.data?.reasons ?? const <Reasons>[])
      if ((r.id ?? '').isNotEmpty)
        ReportReason(id: r.id!, label: r.name ?? r.id!),
  ];

  /// Reasons of the complaint flow; rows without an id are dropped.
  static List<ReportReason> fromComplaintsModel(
    ReportProductComplaintsTypesModel model,
  ) => [
    for (final c in model.data?.complaints ?? const <Complaints>[])
      if (c.id != null) ReportReason(id: '${c.id}', label: c.text ?? ''),
  ];
}
