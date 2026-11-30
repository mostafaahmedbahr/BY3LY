// Platform-selecting facade for TLS pinning (F-04).
//
// On native platforms the `dart:io` implementation gives Dio an `HttpClient`
// whose trust store contains only our bundled/rotated CA anchors. On the web
// the no-op stub keeps the app buildable; browser TLS remains in charge.
export 'certificate_pinning_stub.dart'
    if (dart.library.io) 'certificate_pinning_io.dart';
