import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:by3ly/core/extensions/log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Listens for system screenshots (native `by3ly/screenshot` channel) and
/// grabs the app's current frame so it can be shown in the feedback sheet.
///
/// Detection works on iOS and on Android 14+ only; older Android versions
/// don't expose a screenshot event without storage permissions.
class ScreenshotFeedbackController {
  ScreenshotFeedbackController._();

  static const _channel = EventChannel('by3ly/screenshot');

  /// Wraps the whole app; captured instead of the system image so no
  /// gallery permission is needed.
  static final GlobalKey boundaryKey = GlobalKey();

  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Starts listening; [onScreenshot] receives the captured PNG bytes.
  static StreamSubscription<dynamic>? listen(
    void Function(Uint8List png) onScreenshot,
  ) {
    if (!isSupported) return null;
    return _channel.receiveBroadcastStream().listen(
      (_) async {
        final png = await capture();
        if (png != null) onScreenshot(png);
      },
      onError: (Object e) => logError('ScreenshotFeedback: $e'),
    );
  }

  /// Renders the current app frame to PNG, or null if it isn't painted.
  static Future<Uint8List?> capture() async {
    try {
      final boundary =
          boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final view = WidgetsBinding.instance.platformDispatcher.implicitView;
      final ratio = (view?.devicePixelRatio ?? 2.0).clamp(1.0, 2.5);
      final image = await boundary.toImage(pixelRatio: ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data?.buffer.asUint8List();
    } catch (e) {
      logError('ScreenshotFeedback: capture failed — $e');
      return null;
    }
  }
}
