import 'package:by3ly/core/utils/app_theme/app_theme_extension.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/utils/new_toast/toast.dart';
import '../../../data/models/payment_methods_model.dart';
import 'brand_logo.dart';
import 'payment_method_brand.dart';

/// Selectable payment-method card with the official company logo,
/// account number chip and copy button — the same card everywhere
/// (package transfer page and add-ad payment sheet).
class TransferMethodCard extends StatelessWidget {
  const TransferMethodCard({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final brand = brandForPaymentMethod(method);
    // Dark brand colors (e.g. Etisalat black) need a readable shade
    // on the dark surface.
    final brandColor =
        context.isDarkMode && brand.color.computeLuminance() < 0.25
        ? context.colors.text
        : brand.color;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: context.colors.surface,
          border: Border.all(
            color: selected ? brandColor : context.colors.border,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Official company logo.
            Stack(
              clipBehavior: Clip.none,
              children: [
                BrandLogo(
                  kind: brand.kind,
                  fallbackIcon: brand.icon,
                  fallbackColor: brand.color,
                ),
                if (selected)
                  Positioned(
                    bottom: -4,
                    right: -4,
                    child: Container(
                      decoration: BoxDecoration(
                        // Same as the card, so the check looks cut out.
                        color: context.colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: brand.color,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.name ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: brandColor,
                    ),
                  ),
                  if ((method.account?.trim().isNotEmpty ?? false)) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        method.account!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: brandColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if ((method.account?.trim().isNotEmpty ?? false))
              IconButton(
                tooltip: context.tr(LocaleKeys.copyNumber),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: method.account!));
                  Toast.showSuccessToast(
                    msg: context.tr(LocaleKeys.numberCopied),
                    context: context,
                  );
                },
                icon: Icon(Icons.copy_rounded, size: 18, color: brandColor),
              ),
          ],
        ),
      ),
    );
  }
}
