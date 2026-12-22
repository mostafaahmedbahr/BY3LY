import 'dart:async';

import 'package:app_links/app_links.dart';

import '../app_services/remote_services/service_locator.dart';
import '../extensions/log.dart';
import '../routing/app_router.dart';
import '../routing/routes.dart';

/// Opens ad links such as `https://by3li.com/ad/158` on the product details
/// screen.
///
/// The splash screen owns navigation at startup and a logged-out user is sent
/// to login, so a link is held until [LayoutView] is on screen (see
/// [attachLayout]); a link that arrives while the layout is already shown is
/// opened at once.
class DeepLinkHandler {
  DeepLinkHandler._();

  static const _hosts = {'by3li.com', 'www.by3li.com'};

  static StreamSubscription<Uri>? _subscription;

  /// Product id from a link that arrived before the layout was ready.
  static int? _pendingProductId;

  /// Number of mounted [LayoutView]s. A counter, not a flag: when the layout
  /// is replaced by a new one, the new one mounts before the old is disposed.
  static int _mountedLayouts = 0;

  /// Call once before runApp. The stream also delivers the link that
  /// launched the app, so there is no separate initial-link lookup.
  static void start() {
    if (_subscription != null) return;
    _subscription = AppLinks().uriLinkStream.listen(
      _handle,
      onError: (Object e) => logError('Deep link stream failed: $e'),
    );
  }

  /// Returns the ad id of a by3li.com ad link, or null for any other URI.
  static int? productIdFrom(Uri uri) {
    if (!_hosts.contains(uri.host.toLowerCase())) return null;
    final segments = uri.pathSegments;
    final index = segments.indexOf('ad');
    if (index == -1 || index + 1 >= segments.length) return null;
    return int.tryParse(segments[index + 1]);
  }

  /// [LayoutView] calls this after its first frame; opens a held link.
  static void attachLayout() {
    _mountedLayouts++;
    final id = _pendingProductId;
    if (id == null) return;
    _pendingProductId = null;
    _open(id);
  }

  /// [LayoutView] calls this from dispose.
  static void detachLayout() {
    if (_mountedLayouts > 0) _mountedLayouts--;
  }

  static void _handle(Uri uri) {
    final id = productIdFrom(uri);
    if (id == null) {
      logWarning('Ignored deep link: $uri');
      return;
    }
    if (_mountedLayouts > 0) {
      _open(id);
    } else {
      _pendingProductId = id;
    }
  }

  static void _open(int productId) {
    final navigator = getIt<AppRouter>().navigatorKey.currentState;
    if (navigator == null) {
      _pendingProductId = productId;
      return;
    }
    navigator.pushNamed(
      Routes.productDetailsView,
      arguments: {'productId': productId, 'type': 'home'},
    );
  }
}
