import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:by3ly/core/shared_widgets/image_source_sheet.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/packages_cubit.dart';

/// Tap to pick the transfer receipt from the camera or gallery; shows the
/// picked image with a "change" badge.
class ReceiptPicker extends StatelessWidget {
  const ReceiptPicker({super.key, this.enabled = true});

  final bool enabled;

  Future<void> _pick(BuildContext context, PackagesCubit cubit) async {
    final source = await showImageSourceSheet(context);
    if (source == null || !context.mounted) return;
    await cubit.pickReceipt(source);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PackagesCubit>();
    final receipt = cubit.receiptImage;
    return InkWell(
      onTap: enabled ? () => _pick(context, cubit) : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.colors.border),
        ),
        child: receipt == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    size: 34,
                    color: AppColors.mainColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(LocaleKeys.uploadTransferReceipt),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.file(File(receipt.path), fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        context.tr(LocaleKeys.changeImage),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
