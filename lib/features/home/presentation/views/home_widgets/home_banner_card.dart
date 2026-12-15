import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/banners_model.dart';
import 'banner_link.dart';

/// One slide of the home banner carousel: image, bottom scrim, optional
/// title/description and — for allowlisted links only — an arrow button.
class HomeBannerCard extends StatelessWidget {
  const HomeBannerCard({super.key, required this.banner});

  final BannerItem banner;

  static const _radius = BorderRadius.all(Radius.circular(22));

  Future<void> _open(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      logWarning('HomeBannerCard: failed to open banner link — $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only show/act on links that passed the allowlist.
    final link = BannerLink.normalizeUrl(banner.link);
    final title = banner.title?.trim() ?? '';
    final description = banner.description?.trim() ?? '';
    final hasText = title.isNotEmpty || description.isNotEmpty;

    return InkWell(
      onTap: link == null ? null : () => _open(link),
      borderRadius: _radius,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: AppColors.mainColor.withValues(alpha: 0.16),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: _radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomNetWorkImage(
                raduis: 0,
                width: double.infinity,
                fit: BoxFit.cover,
                imageUrl: banner.image ?? '',
              ),
              // Cinematic bottom scrim.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                    stops: const [0.45, 1.0],
                  ),
                ),
              ),
              if (hasText)
                Positioned(
                  left: 16,
                  right: link != null ? 64 : 16,
                  bottom: 14,
                  child: _BannerText(title: title, description: description),
                ),
              if (link != null)
                const Positioned(right: 14, bottom: 14, child: _ArrowButton()),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerText extends StatelessWidget {
  const _BannerText({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
        if (description.isNotEmpty)
          Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12.5,
            ),
          ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      width: 38,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.arrow_forward_rounded,
        size: 20,
        color: Color(0xff1F2937),
      ),
    );
  }
}
