import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SearchResultsCount extends StatelessWidget {
  const SearchResultsCount({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        '${context.tr(LocaleKeys.productsShow)} ($count)',
        style: AppStyles.textStyle14W500White.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}
