import 'package:flutter/material.dart';

/// Rebuilds the whole subtree when the theme's brightness changes.
///
/// Most widgets read colors from the static `AppColors` getters instead of
/// `Theme.of(context)`, so they do not depend on the theme and Flutter would
/// not rebuild them on a switch: they kept the old colors until a hot reload.
/// Place this below `MaterialApp` (in its `builder`), where the new theme is
/// visible and `AppColors.isDark` is already in sync.
class ThemeRebuilder extends StatefulWidget {
  const ThemeRebuilder({super.key, required this.child});

  final Widget child;

  @override
  State<ThemeRebuilder> createState() => _ThemeRebuilderState();
}

class _ThemeRebuilderState extends State<ThemeRebuilder> {
  Brightness? _brightness;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_brightness != null && _brightness != brightness) {
      _markSubtreeDirty();
    }
    _brightness = brightness;
  }

  void _markSubtreeDirty() {
    void markDirty(Element element) {
      element.markNeedsBuild();
      element.visitChildren(markDirty);
    }

    (context as Element).visitChildren(markDirty);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
