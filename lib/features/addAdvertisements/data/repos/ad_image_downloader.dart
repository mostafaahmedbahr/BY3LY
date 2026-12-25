import 'package:dio/dio.dart';

/// Downloads an image already on the server so it can be uploaded again.
typedef AdImageDownloader = Future<MultipartFile> Function(String url);

/// Throws unless [url] answers with a real image, so an error page is never
/// uploaded in its place.
///
/// Uses its own client: the urls are public, so the user's token must not
/// be sent along.
Future<MultipartFile> downloadAdImage(String url) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.bytes,
    ),
  );
  try {
    final response = await dio.get<List<int>>(url);
    final bytes = response.data ?? const <int>[];
    final header = response.headers.value(Headers.contentTypeHeader) ?? '';
    final type = header.isEmpty ? null : DioMediaType.parse(header);
    if (bytes.isEmpty || type?.type != 'image') {
      throw FormatException('Not an image ($header, ${bytes.length} bytes)');
    }
    // The urls have no file name; the server needs one with an extension.
    final extension = type!.subtype == 'jpeg' ? 'jpg' : type.subtype;
    return MultipartFile.fromBytes(
      bytes,
      filename: '${Uri.parse(url).pathSegments.last}.$extension',
      contentType: DioMediaType(type.type, type.subtype),
    );
  } finally {
    dio.close();
  }
}
