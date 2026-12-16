import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/features/reportProduct/data/report_product_repos/report_product_repos.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../../../../core/general_models/general_model.dart';
import '../report_product_models/add_complaint_model.dart';
import '../report_product_models/report_model.dart';
import '../report_product_models/report_product_model.dart';

class ReportProductsReposImpl implements ReportProductsRepos {
  ReportProductsReposImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, ReportProductComplaintsTypesModel>>
  getComplaintsTypes() => _guard('getComplaintsTypes', () async {
    final response = await apiService.getData(
      endPoint: EndPoints.complaintsTypes,
    );
    return ReportProductComplaintsTypesModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, AddComplaintModel>> addComplaint({
    int? sellerId,
    int? productId,
    required String message,
    required int complaintId,
  }) => _guard('addComplaint', () async {
    final response = await apiService.postData(
      endPoint: EndPoints.addComplaint,
      data: {
        'complaint_id': complaintId,
        'seller_id': sellerId,
        'product_id': productId,
        'message': message,
      },
    );
    return AddComplaintModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, ReportModel>> getReportReasons() =>
      _guard('getReportReasons', () async {
        final response = await apiService.getData(
          endPoint: EndPoints.reportReasons,
        );
        final result = ReportModel.fromJson(response.data);
        logWarning(
          'ReportProductsReposImpl getReportReasons: '
          '${result.data?.reasons?.length ?? 0} reasons',
        );
        return result;
      });

  @override
  Future<Either<Failure, GeneralModel>> reportAd({
    required int sellerId,
    required int productId,
    required String reason,
    required String description,
  }) => _guard('reportAd', () async {
    final response = await apiService.postData(
      endPoint: EndPoints.reportAd,
      data: {
        'seller_id': sellerId,
        'product_id': productId,
        'reason': reason,
        'description': description,
      },
    );
    final result = GeneralModel.fromJson(response.data);
    logWarning(
      'ReportProductsReposImpl reportAd: '
      'status=${result.status} msg=${result.message}',
    );
    return result;
  });

  /// Runs [request] and turns any thrown error into a [Failure].
  Future<Either<Failure, T>> _guard<T>(
    String label,
    Future<T> Function() request,
  ) async {
    try {
      return right(await request());
    } on DioException catch (e) {
      logWarning('ReportProductsReposImpl $label error: $e');
      return left(ServerFailure.fromDioError(e));
    } catch (e, s) {
      logWarning('ReportProductsReposImpl $label error: $e\n$s');
      return left(handleError(e));
    }
  }
}
