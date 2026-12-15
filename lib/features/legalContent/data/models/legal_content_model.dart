/// The static legal pages served by the API:
/// `GET /api/about`, `GET /api/terms`, `GET /api/privacy`.
enum LegalContentType { about, terms, privacy }

// The legal endpoints are loosely typed on the server: `status` can arrive as
// a bool, 0/1 or a string, and `data` is not always a map. The readers below
// keep a malformed payload from crashing the screen.

String? _string(dynamic v) => v?.toString();

bool? _bool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    return switch (v.trim().toLowerCase()) {
      'true' || '1' => true,
      'false' || '0' => false,
      _ => null,
    };
  }
  return null;
}

/// Response envelope of the legal-content endpoints.
class LegalContentModel {
  const LegalContentModel({this.status, this.message, this.data});

  factory LegalContentModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return LegalContentModel(
      status: _bool(json['status']),
      message: _string(json['message']),
      data: raw is Map
          ? LegalPage.fromJson(Map<String, dynamic>.from(raw))
          : null,
    );
  }

  final bool? status;
  final String? message;
  final LegalPage? data;
}

/// One server-rendered legal page (About / Terms / Privacy).
class LegalPage {
  const LegalPage({
    this.title,
    this.content,
    this.language,
    this.direction,
    this.updatedAt,
  });

  factory LegalPage.fromJson(Map<String, dynamic> json) => LegalPage(
    title: _string(json['title']),
    // The pages are served under `content`; `html` is accepted as a fallback
    // so an endpoint answering with the older key still renders.
    content: _string(json['content']) ?? _string(json['html']),
    language: _string(json['language']),
    direction: _string(json['direction']),
    updatedAt: _string(json['updated_at']),
  );

  final String? title;

  /// Body of the page as HTML.
  final String? content;
  final String? language;
  final String? direction;
  final String? updatedAt;

  /// The pages are Arabic-first, so anything but an explicit `ltr` is RTL.
  bool get isRtl => (direction ?? 'rtl').toLowerCase() != 'ltr';
}
