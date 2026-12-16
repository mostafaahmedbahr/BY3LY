import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'receipt_sheet_action.dart';

/// Opens the receipt image at [url] in a bottom sheet.
Future<void> showReceiptSheet(BuildContext context, String url) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => ReceiptSheet(url: url),
  );
}

/// A transfer receipt, with "save to gallery" and "share" actions. Only one
/// action runs at a time.
class ReceiptSheet extends StatefulWidget {
  const ReceiptSheet({super.key, required this.url});

  final String url;

  @override
  State<ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<ReceiptSheet> {
  bool _downloading = false;
  bool _sharing = false;

  bool get _busy => _downloading || _sharing;

  /// Downloads the image into the temp directory and returns its path.
  Future<String> _downloadToTemp() async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await Dio().download(widget.url, path);
    return path;
  }

  Future<void> _saveToGallery() async {
    if (_busy) return;
    setState(() => _downloading = true);
    try {
      final path = await _downloadToTemp();
      if (!mounted) return;
      await Gal.putImage(path);
      if (!mounted) return;
      Toast.showSuccessToast(
        msg: context.tr(LocaleKeys.savedToGallery),
        context: context,
      );
    } catch (_) {
      if (!mounted) return;
      Toast.showErrorToast(
        msg: context.tr(LocaleKeys.receiptSaveFailed),
        context: context,
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _sharing = true);
    try {
      final path = await _downloadToTemp();
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          text: context.tr(LocaleKeys.receiptTitle),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      Toast.showErrorToast(
        msg: context.tr(LocaleKeys.receiptShareFailed),
        context: context,
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxImageHeight = MediaQuery.sizeOf(context).height * 0.62;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: context.colors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr(LocaleKeys.receiptTitle),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.colors.text,
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxImageHeight),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CustomNetWorkImage(
                  imageUrl: widget.url,
                  raduis: 16,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ReceiptSheetAction(
                    icon: Icons.download_rounded,
                    label: context.tr(LocaleKeys.downloadReceipt),
                    busy: _downloading,
                    filled: true,
                    onTap: _saveToGallery,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ReceiptSheetAction(
                    icon: Icons.share_rounded,
                    label: context.tr(LocaleKeys.shareReceipt),
                    busy: _sharing,
                    filled: false,
                    onTap: _share,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
