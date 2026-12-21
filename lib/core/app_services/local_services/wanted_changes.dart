import 'dart:async';

/// App-wide signal fired whenever the user's own "wanted" requests change on
/// the server (published or deleted). Home and the wanted lists listen to it
/// to refresh their data.
class WantedChanges {
  WantedChanges._();

  static final StreamController<void> _controller =
      StreamController<void>.broadcast();

  static Stream<void> get stream => _controller.stream;

  static void notify() => _controller.add(null);
}
