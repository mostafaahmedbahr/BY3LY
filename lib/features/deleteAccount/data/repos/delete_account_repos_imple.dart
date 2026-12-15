import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';

import '../models/delete_account_model.dart';
import 'delete_account_repos.dart';

class DeleteAccountReposImpl implements DeleteAccountRepos {
  DeleteAccountReposImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, DeleteAccountModel>> deleteAccount() async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoints.deleteAccount,
      );
      final result = DeleteAccountModel.fromJson(response.data);
      logWarning('DeleteAccountReposImpl: status=${result.status}');
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }
}
