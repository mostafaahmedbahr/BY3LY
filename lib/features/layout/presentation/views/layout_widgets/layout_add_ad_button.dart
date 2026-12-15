import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Add-ad button floating just above the bottom bar, over the search tab.
class LayoutAddAdButton extends StatelessWidget {
  const LayoutAddAdButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'layout_add_ad',
      onPressed: onPressed,
      backgroundColor: AppColors.mainColor,
      shape: const CircleBorder(),
      tooltip: context.tr(LocaleKeys.addNewAd),
      child: const Icon(Icons.add, color: AppColors.whiteColor),
    );
  }
}

/// Same as [FloatingActionButtonLocation.centerFloat] but sits closer to
/// the bottom bar ([_drop] px lower), still above the search tab icon.
class LoweredCenterFloat extends FloatingActionButtonLocation {
  const LoweredCenterFloat();

  static const double _drop = 30;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final offset = FloatingActionButtonLocation.centerFloat.getOffset(
      scaffoldGeometry,
    );
    return Offset(offset.dx, offset.dy + _drop);
  }
}
