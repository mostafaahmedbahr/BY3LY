import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The backend marks a locked section with `is_available: 0`.
/// A missing value keeps the section available (backward compatible with
/// older API responses).
bool isCategoryAvailable(dynamic isAvailable) {
  if (isAvailable == null) return true;
  if (isAvailable is bool) return isAvailable;
  if (isAvailable is num) return isAvailable != 0;
  final parsed = int.tryParse(isAvailable.toString().trim());
  return parsed == null || parsed != 0;
}

/// Popup shown when the user taps a section that is not available yet.
Future<void> showCategoryUnavailableDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.mainColor.withValues(alpha: 0.10),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.lock_outline_rounded,
          color: AppColors.mainColor,
          size: 26,
        ),
      ),
      title: Text(
        dialogContext.tr(LocaleKeys.categoryUnavailableTitle),
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
      ),
      content: Text(
        dialogContext.tr(LocaleKeys.categoryUnavailableMessage),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, height: 1.5),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(dialogContext.tr(LocaleKeys.ok)),
        ),
      ],
    ),
  );
}

/// Dark overlay with a lock, placed inside a [Stack] on top of a category
/// image so the user can see at a glance that the section is locked.
class CategoryLockOverlay extends StatelessWidget {
  const CategoryLockOverlay({super.key, this.radius = 16, this.iconSize = 22});

  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          color: Colors.black.withValues(alpha: 0.42),
          alignment: Alignment.center,
          child: Icon(
            Icons.lock_outline_rounded,
            color: Colors.white,
            size: iconSize,
          ),
        ),
      ),
    );
  }
}

/// Full-screen state used instead of the sub-sections list when the parent
/// category itself is locked.
class CategoryUnavailablePlaceholder extends StatelessWidget {
  const CategoryUnavailablePlaceholder({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.mainColor.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                size: 42,
                color: AppColors.mainColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.tr(LocaleKeys.categoryUnavailableTitle),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? context.tr(LocaleKeys.categoryUnavailableMessage),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label used in dropdowns: adds a lock icon next to locked sections.
///
/// Uses a [TextSpan] instead of a [Row]/[Expanded] on purpose: dropdown
/// items can be laid out with unbounded width, which breaks flex children.
Widget categoryDropdownLabel(String? name, {required bool locked}) {
  return Text.rich(
    TextSpan(
      children: [
        TextSpan(text: name ?? ''),
        if (locked) ...[
          const TextSpan(text: '  '),
          const WidgetSpan(child: Icon(Icons.lock_outline_rounded, size: 14)),
        ],
      ],
    ),
    overflow: TextOverflow.ellipsis,
  );
}
