import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/chat/presentation/views/chat_widgets/start_chat_button.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

const _onGold = Color(0xff1A1205);

/// Gold "contact now" button that opens a chat with [sellerId].
class SellerContactButton extends StatelessWidget {
  const SellerContactButton({super.key, required this.sellerId});

  final int sellerId;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(15);
    return StartChatButton(
      userId: sellerId,
      builder: (context, isLoading, onPressed) => SizedBox(
        height: 46,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.yellowColor, Color(0xffE08B1B)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: AppColors.yellowColor.withValues(alpha: 0.40),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              borderRadius: radius,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: _onGold,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.chat_outlined,
                              size: 16,
                              color: Colors.black,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              LocaleKeys.contactNow.tr(),
                              style: const TextStyle(
                                color: _onGold,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
