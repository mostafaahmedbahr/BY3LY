import 'dart:async';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import '../force_update_watcher.dart';

/// Wraps the whole app (MaterialApp.builder). While
/// [ForceUpdateWatcher.checking] is true it swallows every touch; the dimmed
/// loader only appears if the check takes longer than a moment, so fast
/// answers do not flash a spinner.
class ForceUpdateResumeBarrier extends StatelessWidget {
  const ForceUpdateResumeBarrier({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        ValueListenableBuilder<bool>(
          valueListenable: ForceUpdateWatcher.checking,
          builder: (_, isChecking, _) =>
              isChecking ? const _CheckingOverlay() : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _CheckingOverlay extends StatefulWidget {
  const _CheckingOverlay();

  @override
  State<_CheckingOverlay> createState() => _CheckingOverlayState();
}

class _CheckingOverlayState extends State<_CheckingOverlay> {
  static const _showLoaderAfter = Duration(milliseconds: 300);

  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_showLoaderAfter, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AbsorbPointer(
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.25),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.mainColor),
            ),
          ),
        ),
      ),
    );
  }
}
