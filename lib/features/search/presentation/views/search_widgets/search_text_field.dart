import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../view_model/search_query_cubit.dart';

class SearchTextField extends StatelessWidget {
  const SearchTextField({super.key});

  @override
  Widget build(BuildContext context) {
    final queryCubit = SearchQueryCubit.get(context);
    return BlocBuilder<SearchQueryCubit, String>(
      buildWhen: (prev, curr) => prev.isEmpty != curr.isEmpty,
      builder: (context, _) => CustomTextFormField(
        controller: queryCubit.controller,
        keyboardType: TextInputType.text,
        hintText: context.tr(LocaleKeys.searchWithBy3ly),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SvgPicture.asset(AppImages.search),
        ),
        suffixIcon: queryCubit.hasQuery
            ? IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: queryCubit.clear,
              )
            : null,
        onChanged: queryCubit.onChanged,
      ),
    );
  }
}
