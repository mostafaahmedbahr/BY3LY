import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/chatbot_model.dart';

abstract class ChatbotRepo {
  Future<Either<Failure, ChatbotModel>> getChatbot();
}
