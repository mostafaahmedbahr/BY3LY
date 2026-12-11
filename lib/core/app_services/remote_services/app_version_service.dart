import 'package:flutter/foundation.dart';

import '../../general_models/app_version_model.dart';
import 'api_service.dart';
import 'end_points.dart';
import 'service_locator.dart';

/// Fetches the latest app version info from the backend on startup.
class AppVersionService {
  const AppVersionService._();

  static Future<AppVersionModel?> fetch() async {
    try {
      final response = await getIt<ApiService>().getData(
        endPoint: EndPoints.appVersion,
      );
      final model = AppVersionModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
      debugPrint('🟢 [AppVersion] status: ${model.status}');
      debugPrint('🟢 [AppVersion] message: ${model.message}');
      debugPrint('🟢 [AppVersion] data: ${model.data.toJson()}');
      return model;
    } catch (e) {
      debugPrint('🔴 [AppVersion] failed: $e');
      return null;
    }
  }
}
