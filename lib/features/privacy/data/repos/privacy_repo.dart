import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../models/settings_model.dart';
import '../models/update_settings_request.dart';

abstract class PrivacyRepo {
  /// The user's contact and notification settings.
  Future<Either<Failure, SettingsModel>> getSettings();

  /// Saves the settings; the response carries the settings as stored.
  Future<Either<Failure, SettingsModel>> updateSettings(
    UpdateSettingsRequest request,
  );
}
