import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/chat/presentation/views/chat_widgets/start_chat_button.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Full-width gradient button that opens the chat with the seller about
/// [productId], or with [userId] directly.
class ContactSellerButton extends StatelessWidget {
  const ContactSellerButton({
    super.key,
    this.productId,
    this.sellerId,
    this.userId,
    this.label,
  });

  final int? productId;
  final int? sellerId;
  final int? userId;

  /// Defaults to "contact seller".
  final String? label;

  static final _radius = BorderRadius.circular(15);

  @override
  Widget build(BuildContext context) {
    return StartChatButton(
      productId: productId,
      sellerId: sellerId,
      userId: userId,
      builder: (context, isLoading, onPressed) => SizedBox(
        width: double.infinity,
        height: 52,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.mainColor, AppColors.secondColor],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: _radius,
            boxShadow: [
              BoxShadow(
                color: AppColors.mainColor.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              borderRadius: _radius,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.chat_bubble_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                          const SizedBox(width: 9),
                          Text(
                            label ?? context.tr(LocaleKeys.contactSeller),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
