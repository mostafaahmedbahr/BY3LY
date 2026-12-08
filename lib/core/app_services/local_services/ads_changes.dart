import 'dart:async';

/// App-wide signal fired whenever the user's own ads change on the server
/// (published, deleted, paused or resumed). Global cubits such as search
/// and profile listen to it to refresh their data.
class AdsChanges {
  AdsChanges._();

  static final StreamController<void> _controller =
      StreamController<void>.broadcast();

  static Stream<void> get stream => _controller.stream;

  static void notify() => _controller.add(null);
}
