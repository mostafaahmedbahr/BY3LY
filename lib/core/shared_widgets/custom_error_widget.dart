import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../lang/locale_keys.dart';
import '../utils/app_images/app_images.dart';

/// Full-area error state: illustration plus a tappable message that retries.
class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({super.key, required this.onTap, this.error});

  /// Retry callback; the message is not tappable when null.
  final VoidCallback? onTap;

  /// Message to show; defaults to a localized generic error.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final message = (error?.trim().isNotEmpty ?? false)
        ? error!
        : context.tr(LocaleKeys.errorUnexpected);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(AppImages.serverErrorImage),
          const SizedBox(height: 10),
          Semantics(
            button: onTap != null,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                // Keeps the retry target at least 48dp tall.
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.colors.accent),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
