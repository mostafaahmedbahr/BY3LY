import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Small dark label over the attached receipt image (changeImage).
class ChangePhotoLabel extends StatelessWidget {
  const ChangePhotoLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        context.tr(LocaleKeys.changeImage),
        style: const TextStyle(fontSize: 11, color: Colors.white),
      ),
    );
  }
}
