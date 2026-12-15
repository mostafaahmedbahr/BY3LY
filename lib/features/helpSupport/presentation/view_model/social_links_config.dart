import 'package:flutter/material.dart';

/// Official By3ly social channels. App-owned constants only: these links
/// never come from the server, so they don't go through ExternalLinkGuard.
class SocialLinksConfig {
  const SocialLinksConfig._();

  static final Uri facebook = Uri.parse(
    'https://www.facebook.com/profile.php?id=61597090070313',
  );
  static final Uri instagram = Uri.parse(
    'https://www.instagram.com/by3ly2026/',
  );
  static final Uri tiktok = Uri.parse('https://www.tiktok.com/@by3li.com');

  /// WhatsApp number in local format (01141346668) → international, no '+'.
  static final Uri whatsapp = Uri.parse('https://wa.me/201141346668');

  static final List<SocialLink> all = [
    SocialLink(
      name: 'Facebook',
      uri: facebook,
      svg: _facebookSvg,
      background: const LinearGradient(
        colors: [Color(0xff1877F2), Color(0xff1877F2)],
      ),
    ),
    SocialLink(
      name: 'Instagram',
      uri: instagram,
      svg: _instagramSvg,
      background: const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          Color(0xffFEDA75),
          Color(0xffFA7E1E),
          Color(0xffD62976),
          Color(0xff962FBF),
          Color(0xff4F5BD5),
        ],
      ),
    ),
    SocialLink(
      name: 'TikTok',
      uri: tiktok,
      svg: _tiktokSvg,
      background: const LinearGradient(
        colors: [Color(0xff010101), Color(0xff010101)],
      ),
    ),
    SocialLink(
      name: 'WhatsApp',
      uri: whatsapp,
      svg: _whatsappSvg,
      background: const LinearGradient(
        colors: [Color(0xff25D366), Color(0xff25D366)],
      ),
    ),
  ];

  // Inline white brand glyphs (no new asset files, so Shorebird patches
  // stay Dart-only).
  static const String _facebookSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#fff">'
      '<path d="M14 13.5h2.5l1-4H14v-2c0-1.03 0-2 2-2h1.5V2.14c-.326-.043-1.557-.14-2.857-.14C11.928 2 10 3.657 10 6.7v2.8H7v4h3V22h4v-8.5z"/>'
      '</svg>';

  static const String _instagramSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2">'
      '<rect x="3" y="3" width="18" height="18" rx="5"/>'
      '<circle cx="12" cy="12" r="4"/>'
      '<circle cx="17.5" cy="6.5" r="1.2" fill="#fff" stroke="none"/>'
      '</svg>';

  static const String _tiktokSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#fff">'
      '<path d="M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z"/>'
      '</svg>';

  static const String _whatsappSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#fff">'
      '<path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/>'
      '</svg>';
}

class SocialLink {
  const SocialLink({
    required this.name,
    required this.uri,
    required this.svg,
    required this.background,
  });

  final String name;
  final Uri uri;
  final String svg;
  final Gradient background;
}
