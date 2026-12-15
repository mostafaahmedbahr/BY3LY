import 'package:url_launcher/url_launcher.dart';

import '../../../../core/extensions/log.dart';
import 'help_support_config.dart';
import 'social_links_config.dart';

/// Opens the app-owned support channels (mail, dialer, social pages).
///
/// Every method returns false instead of throwing, so the UI can fall back
/// (copy to clipboard / error toast).
class SupportContactLauncher {
  const SupportContactLauncher._();

  /// Opens the mail client with an optional prefilled subject.
  static Future<bool> sendEmail({String? subject}) =>
      _launchLocal(HelpSupportConfig.buildMailtoUri(subject: subject));

  /// Opens the dialer with the support line.
  static Future<bool> makePhoneCall() =>
      _launchLocal(HelpSupportConfig.buildTelUri());

  /// Opens a social page in its app, or in the browser when it isn't
  /// installed.
  static Future<bool> openSocial(SocialLink link) async {
    try {
      // No canLaunchUrl here: on Android 11+ it returns false for https
      // without extra <queries>, even though launching works fine.
      return await launchUrl(link.uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      logError('SupportContactLauncher: launch error for ${link.name} — $e');
      return false;
    }
  }

  static Future<bool> _launchLocal(Uri uri) async {
    // Only the app-owned email/phone constants may ever be launched.
    if (!_isTrustedLocalAction(uri)) {
      logWarning('SupportContactLauncher: blocked untrusted launch target');
      return false;
    }
    try {
      if (!await canLaunchUrl(uri)) {
        logWarning('SupportContactLauncher: cannot launch $uri');
        return false;
      }
      return await launchUrl(uri);
    } catch (e) {
      logError('SupportContactLauncher: launch error for $uri — $e');
      return false;
    }
  }

  static bool _isTrustedLocalAction(Uri uri) {
    return switch (uri.scheme) {
      'mailto' => uri.userInfo.isEmpty && uri.path == HelpSupportConfig.email,
      'tel' => uri.path == HelpSupportConfig.phoneE164,
      _ => false,
    };
  }
}
