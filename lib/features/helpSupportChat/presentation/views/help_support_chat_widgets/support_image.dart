import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Resolves a possibly-relative image URL returned by the API to an
/// absolute one. The API returns paths such as `/api/support/messages/12/image`.
String supportImageUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return '';
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  if (value.startsWith('/')) {
    // Host-absolute path (carries the /api prefix itself).
    final base = Uri.parse(EndPoints.baseUrl);
    return '${base.scheme}://${base.authority}$value';
  }
  final cleanBase = EndPoints.baseUrl.endsWith('/')
      ? EndPoints.baseUrl
      : '${EndPoints.baseUrl}/';
  return '$cleanBase$value';
}

/// Support image streaming requires the same bearer token as the rest of the
/// API, so the headers must be passed explicitly to the image loader.
Map<String, String> supportImageHeaders() {
  final savedLang = CacheHelper.getData(key: StorageKeys.language);
  // The support cubit awaits getUserToken() in init() before the first
  // render, so the static is populated at this point on this screen.
  final token = CacheTokenManger.userToken;
  return {
    'Accept': 'application/json',
    'lang': (savedLang is String && savedLang.isNotEmpty) ? savedLang : 'ar',
    if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
  };
}

/// Full-screen viewer for a support attachment.
void showSupportImage(BuildContext context, String? rawUrl) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: () => Navigator.pop(dialogContext),
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: SupportNetworkImage(
            rawUrl: rawUrl,
            fit: BoxFit.contain,
            errorColor: Colors.white,
            centerPlaceholder: false,
          ),
        ),
      ),
    ),
  );
}

/// Auth-aware network image for support attachments.
class SupportNetworkImage extends StatelessWidget {
  const SupportNetworkImage({
    super.key,
    required this.rawUrl,
    this.fit = BoxFit.cover,
    this.errorColor,
    this.centerPlaceholder = true,
  });

  final String? rawUrl;
  final BoxFit fit;
  final Color? errorColor;
  final bool centerPlaceholder;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: supportImageUrl(rawUrl),
      httpHeaders: supportImageHeaders(),
      fit: fit,
      placeholder: (_, _) => centerPlaceholder
          ? const Center(child: CustomLoading())
          : const CustomLoading(),
      errorWidget: (_, _, _) =>
          Icon(Icons.broken_image_outlined, color: errorColor),
    );
  }
}
