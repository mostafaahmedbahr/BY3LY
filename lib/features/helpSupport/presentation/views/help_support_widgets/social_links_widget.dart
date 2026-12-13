import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/helpSupport/presentation/view-model/social_links_config.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Follow us on" card: a row of round brand logos. Each one opens the
/// official page in its app (Facebook / Instagram / TikTok / WhatsApp),
/// or in the browser when the app isn't installed.
class SocialLinksWidget extends StatelessWidget {
  const SocialLinksWidget({super.key});

  Future<void> _open(BuildContext context, SocialLink link) async {
    var ok = false;
    try {
      // No canLaunchUrl here: on Android 11+ it returns false for https
      // without extra <queries>, even though launching works fine.
      ok = await launchUrl(link.uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      logError('SocialLinksWidget: launch error for ${link.name} — $e');
    }
    if (!ok && context.mounted) {
      Toast.showErrorToast(
        context: context,
        msg: context.tr(LocaleKeys.couldNotOpenLink),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          Text(
            context.tr(LocaleKeys.followUs),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final link in SocialLinksConfig.all)
                _SocialButton(link: link, onTap: () => _open(context, link)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.link, required this.onTap});

  final SocialLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: link.name,
      child: Tooltip(
        message: link.name,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: link.background,
            ),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: SvgPicture.string(link.svg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
