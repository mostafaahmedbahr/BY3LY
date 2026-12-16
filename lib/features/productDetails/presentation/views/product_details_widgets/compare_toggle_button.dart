import 'package:by3ly/core/utils/app_theme/app_theme_extension.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_cubit.dart';
import 'package:by3ly/features/compare/presentation/view_model/compare_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

/// Adds the product to, or removes it from, the compare basket. Opens the
/// compare page as soon as the basket holds two products.
class CompareToggleButton extends StatelessWidget {
  const CompareToggleButton({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompareCubit, CompareStates>(
      builder: (context, _) {
        final compareCubit = context.read<CompareCubit>();
        final inBasket = compareCubit.isInBasket(productId);
        return InkWell(
          onTap: () => _toggle(context, compareCubit),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              // Theme surface, not plain white: the label uses
              // context.colors.text, which is white in dark mode.
              color: inBasket
                  ? AppColors.mainColor
                  : context.colors.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(24),
              border: inBasket
                  ? null
                  : Border.all(
                      color: context.isDarkMode
                          ? context.colors.border
                          : Colors.white,
                      width: 1.2,
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AppImages.cpmpration,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    inBasket ? Colors.white : context.colors.accent,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.compration.tr(),
                  style: AppStyles.textStyle12W600Gary(context).copyWith(
                    color: inBasket ? Colors.white : context.colors.text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _toggle(BuildContext context, CompareCubit compareCubit) {
    final added = compareCubit.toggleBasket(productId);
    if (!added) {
      Toast.showSuccessToast(
        msg: context.tr(LocaleKeys.removeFromCompare),
        context: context,
      );
      return;
    }
    final count = compareCubit.basketIds.length;
    if (count >= 2) {
      context.pushNamed(Routes.compareView);
    } else {
      Toast.showSuccessToast(
        msg: '${context.tr(LocaleKeys.addToCompare)} ($count/2)',
        context: context,
      );
    }
  }
}
