import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/otp_cubit.dart';

/// Branded activation header: gold key icon chip + headline + the email
/// chip the code was sent to.
class OtpHeader extends StatelessWidget {
  const OtpHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _KeyBadge(),
            const SizedBox(width: 12),
            Text(
              context.tr(LocaleKeys.confirmEmail),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                height: 1.2,
              ).copyWith(color: context.colors.text),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.tr(LocaleKeys.checkEmail),
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        _EmailChip(email: context.read<OtpCubit>().email),
      ],
    );
  }
}

class _KeyBadge extends StatelessWidget {
  const _KeyBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        color: AppColors.yellowColor.withValues(alpha: 0.16),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.yellowColor.withValues(alpha: 0.65),
          width: 1.4,
        ),
      ),
      child: const Icon(
        Icons.key_rounded,
        size: 22,
        color: AppColors.yellowColor,
      ),
    );
  }
}

/// Gold-bordered pill with the email the code was sent to.
class _EmailChip extends StatelessWidget {
  const _EmailChip({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.mainColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.mainColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.mark_email_unread_rounded,
            size: 17,
            color: AppColors.mainColor,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.mainColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
