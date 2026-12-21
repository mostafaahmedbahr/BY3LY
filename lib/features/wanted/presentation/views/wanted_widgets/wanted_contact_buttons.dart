import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/home/data/models/home_model.dart';
import 'package:by3ly/features/productDetails/presentation/views/product_details_widgets/contact_seller_button.dart';
import 'package:by3ly/features/productDetails/presentation/views/product_details_widgets/product_outline_action.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Chat and call buttons, each shown only when the requester allows it.
class WantedContactButtons extends StatelessWidget {
  const WantedContactButtons({super.key, required this.requester});

  final ProductSeller requester;

  /// Opens the dialer; copies the number when there is none.
  Future<void> _call(BuildContext context, String phone) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (e) {
      logWarning('WantedContactButtons: dialer failed: $e');
    }
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    Toast.showSuccessToast(
      context: context,
      msg: context.tr(LocaleKeys.copiedToClipboard),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Digits only: the number comes from another user's profile.
    final phone = (requester.phone ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    return Column(
      children: [
        if (requester.canChat == true && requester.id != null)
          ContactSellerButton(
            userId: requester.id,
            label: context.tr(LocaleKeys.contactRequester),
          ),
        if (requester.canCall == true && phone.isNotEmpty) ...[
          const SizedBox(height: 12),
          ProductOutlineAction(
            icon: Icons.phone_rounded,
            label: '${context.tr(LocaleKeys.call)}  \u2066$phone\u2069',
            onTap: () => _call(context, phone),
          ),
        ],
      ],
    );
  }
}
