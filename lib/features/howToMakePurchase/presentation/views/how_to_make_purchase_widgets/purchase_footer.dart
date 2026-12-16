import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/last_updated_label.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/helpSupportChat/presentation/views/help_support_chat_view.dart';
import 'package:by3ly/features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

/// Footer beneath the instructions: optional last-updated line
/// and a 'contact support' shortcut.
class PurchaseFooter extends StatelessWidget {
  const PurchaseFooter({super.key, this.updatedAt});

  /// Raw `updated_at` string from the server (ISO-ish formats tolerated).
  final String? updatedAt;

  @override
  Widget build(BuildContext context) {
    final trimmed = updatedAt?.trim();
    final showUpdated = trimmed != null && trimmed.isNotEmpty;
    return Column(
      children: [
        const SizedBox(height: 18),
        Divider(height: 1, color: context.colors.border),
        const SizedBox(height: 14),
        if (showUpdated)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LastUpdatedLabel(
              rawUpdatedAt: trimmed,
              color: context.colors.textSecondary,
            ),
          ),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _openSupportChat(context),
            icon: const Icon(Icons.headset_mic_rounded, size: 19),
            label: Text(context.tr(LocaleKeys.contactSupport)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.mainColor,
              side: BorderSide(
                color: AppColors.mainColor.withValues(alpha: 0.45),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The support thread is account-scoped, so visitors are asked to log in
  /// first; the unread badge is refreshed on return.
  Future<void> _openSupportChat(BuildContext context) async {
    if (!await GuestGuard.requireLogin(context)) return;
    if (!context.mounted) return;
    await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: const HelpSupportChatView(),
      ),
    );
    if (context.mounted) context.read<SupportUnreadCubit>().refresh();
  }
}
