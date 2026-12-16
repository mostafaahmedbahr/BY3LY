import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:by3ly/core/utils/app_theme/app_theme_extension.dart';
import 'force_update_api_message.dart';
import 'force_update_reveal.dart';
import 'force_update_store_button.dart';

/// Rounded bottom sheet: title, default message, optional backend message and
/// the store button, each revealed in turn by [intro].
class ForceUpdateSheet extends StatelessWidget {
  const ForceUpdateSheet({
    super.key,
    required this.intro,
    required this.message,
    required this.opening,
    required this.onUpdate,
  });

  final Animation<double> intro;

  /// Backend `update_message`; hidden when null.
  final String? message;

  /// True while the store link is being opened.
  final bool opening;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.appBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 30,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(26.w, 30.h, 26.w, 20.h),
          child: Column(
            children: [
              ForceUpdateReveal(
                intro: intro,
                begin: 0.25,
                child: Text(
                  LocaleKeys.forceUpdateTitle.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                    color: context.appText,
                  ),
                ),
              ),
              Gap(12.h),
              ForceUpdateReveal(
                intro: intro,
                begin: 0.32,
                child: Text(
                  LocaleKeys.forceUpdateMessage.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    height: 1.7,
                    color: context.appTextSecondary,
                  ),
                ),
              ),
              if (message != null) ...[
                Gap(18.h),
                ForceUpdateReveal(
                  intro: intro,
                  begin: 0.4,
                  child: ForceUpdateApiMessage(text: message),
                ),
              ],
              const Spacer(),
              ForceUpdateReveal(
                intro: intro,
                begin: 0.48,
                child: ForceUpdateStoreButton(
                  label: LocaleKeys.updateNow.tr(),
                  loading: opening,
                  onTap: onUpdate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
