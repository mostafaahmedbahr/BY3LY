import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/helpSupport/presentation/view_model/help_support_config.dart';
import 'package:by3ly/features/helpSupport/presentation/view_model/support_contact_launcher.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'help_support_chat_tile.dart';
import 'help_support_chatbot_tile.dart';
import 'help_support_list_item_widget.dart';
import 'social_links_widget.dart';

class HelpSupportViewBody extends StatelessWidget {
  const HelpSupportViewBody({super.key});

  static const _emailColor = Color(0xff2563EB);
  static const _phoneColor = Color(0xff16A34A);

  /// Copies the support contact to the clipboard and tells the user —
  /// used when neither a mail client nor a dialer is available.
  Future<void> _copyAndNotify(BuildContext context, String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      // Clipboard is best-effort.
    }
    if (!context.mounted) return;
    Toast.showSuccessToast(
      context: context,
      msg: context.tr(LocaleKeys.copiedToClipboard),
    );
  }

  /// Runs [launch]; when it fails, copies [fallback] instead.
  Future<void> _launchOrCopy(
    BuildContext context,
    Future<bool> Function() launch,
    String fallback,
  ) async {
    final ok = await launch();
    if (!ok && context.mounted) await _copyAndNotify(context, fallback);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          const HelpSupportChatbotTile(),
          const HelpSupportChatTile(),
          HelpSupportListItemWidget(
            icon: Icons.mail_rounded,
            iconColor: _emailColor,
            title: context.tr(LocaleKeys.email),
            subTitle: HelpSupportConfig.email,
            onTap: () {
              final subject = context.tr(LocaleKeys.helpAndSupport);
              _launchOrCopy(
                context,
                () => SupportContactLauncher.sendEmail(subject: subject),
                HelpSupportConfig.email,
              );
            },
          ),
          HelpSupportListItemWidget(
            icon: Icons.phone_rounded,
            iconColor: _phoneColor,
            title: context.tr(LocaleKeys.callUs),
            subTitle: HelpSupportConfig.phone,
            onTap: () => _launchOrCopy(
              context,
              SupportContactLauncher.makePhoneCall,
              HelpSupportConfig.phone,
            ),
          ),
          const SocialLinksWidget(),
          // FAQ section is hidden for now; re-enable with:
          // const SizedBox(height: 16),
          // const CommonQuestionsWidget(),
        ],
      ),
    );
  }
}
