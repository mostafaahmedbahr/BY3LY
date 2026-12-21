import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/app_services/remote_services/api_service.dart';
import '../../../../core/app_services/remote_services/end_points.dart';
import '../models/chatbot_model.dart';
import 'chatbot_repo.dart';

class ChatbotRepoImpl implements ChatbotRepo {
  ChatbotRepoImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<Either<Failure, ChatbotModel>> getChatbot() async {
    try {
      final response = await _apiService.getData(endPoint: EndPoints.chatbot);
      return right(ChatbotModel.fromJson(response.data));
    } catch (e, s) {
      logWarning('ChatbotRepoImpl getChatbot error: $e\n$s');
      return left(handleError(e));
    }
  }
}
