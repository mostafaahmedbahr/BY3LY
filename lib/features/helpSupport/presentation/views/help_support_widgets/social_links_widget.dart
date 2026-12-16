import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/helpSupport/presentation/view_model/social_links_config.dart';
import 'package:by3ly/features/helpSupport/presentation/view_model/support_contact_launcher.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// "Follow us on" card: a row of round brand logos. Each one opens the
/// official page in its app (Facebook / Instagram / TikTok / WhatsApp),
/// or in the browser when the app isn't installed.
class SocialLinksWidget extends StatelessWidget {
  const SocialLinksWidget({super.key});

  Future<void> _open(BuildContext context, SocialLink link) async {
    final ok = await SupportContactLauncher.openSocial(link);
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
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border, width: 1),
      ),
      child: Column(
        children: [
          Text(
            context.tr(LocaleKeys.followUs),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.colors.text,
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
