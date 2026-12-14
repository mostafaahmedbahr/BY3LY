import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'register_avatar_picker.dart';

/// Banner image with the back button, the title and the avatar picker.
class RegisterHeader extends StatelessWidget {
  const RegisterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230.h,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Image.asset(
            AppImages.appBarImage,
            fit: BoxFit.cover,
            width: double.infinity,
          ),
          const Positioned(top: 6, left: 0, right: 0, child: _TopBar()),
          const Positioned(bottom: 0, child: RegisterAvatarPicker()),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const _BackButton(),
        Text(
          context.tr(LocaleKeys.register),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        // Mirror spacer — keeps the title optically centered.
        const SizedBox(width: 48),
      ],
    );
  }
}

/// Frosted circle back button — matches the app's premium bars.
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      label: context.tr(LocaleKeys.back),
      child: IconButton(
        onPressed: Navigator.of(context).pop,
        icon: Container(
          height: 36,
          width: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Icon(
            isRtl
                ? Icons.arrow_back_ios_rounded
                : Icons.arrow_forward_ios_rounded,
            color: Colors.white,
            size: 17,
          ),
        ),
      ),
    );
  }
}
