import 'package:flutter/foundation.dart';

/// The app's single logging sink.
///
/// Every log line in the app goes through these helpers, so this is the only
/// place that writes to the console. Output is limited to debug builds:
/// release and profile builds never log. Pass secrets through
/// `log_redactor.dart` before logging them.
void logError(String? msg) => _log(msg, _red);

void logSuccess(String? msg) => _log(msg, _green);

void logWarning(String? msg) => _log(msg, _yellow);

const String _red = '\x1B[31m';
const String _green = '\x1B[32m';
const String _yellow = '\x1B[33m';
const String _reset = '\x1B[0m';

void _log(String? msg, String color) {
  if (kDebugMode) debugPrint('$color$msg$_reset');
}
