import '../../extensions/log.dart';
import '../../general_models/app_version_model.dart';
import 'api_service.dart';
import 'end_points.dart';
import 'service_locator.dart';

/// Fetches the latest app version info from the backend on startup.
class AppVersionService {
  const AppVersionService._();

  /// Returns null when the request or the payload fails.
  static Future<AppVersionModel?> fetch() async {
    try {
      final response = await getIt<ApiService>().getData(
        endPoint: EndPoints.appVersion,
      );
      final model = AppVersionModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
      logSuccess('[AppVersion] ${model.data.toJson()}');
      return model;
    } catch (e) {
      logError('[AppVersion] failed: $e');
      return null;
    }
  }
}
