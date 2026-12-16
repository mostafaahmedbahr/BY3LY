import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';

/// Divider, heading and the collapsible description text.
class ProductDescription extends StatelessWidget {
  const ProductDescription({super.key, required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, color: context.colors.border),
        const CustomSizedBox(height: 12),
        Text(
          context.tr(LocaleKeys.desAboutProduct),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: context.colors.text,
          ),
        ),
        const CustomSizedBox(height: 6),
        ReadMoreText(
          description,
          trimLines: 2,
          colorClickableText: AppColors.mainColor,
          trimMode: TrimMode.Line,
          trimCollapsedText: context.tr(LocaleKeys.seeMore),
          trimExpandedText: context.tr(LocaleKeys.seeLess),
          style: TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: context.colors.text,
          ),
          moreStyle: const TextStyle(
            fontSize: 13.5,
            height: 1.6,
            fontWeight: FontWeight.w700,
            color: AppColors.mainColor,
          ),
        ),
      ],
    );
  }
}
