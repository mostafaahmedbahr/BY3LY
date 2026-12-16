import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../features/layout/presentation/view_model/layout_cubit.dart';
import '../../features/layout/presentation/view_model/layout_tab.dart';
import '../utils/app_images/app_images.dart';
import 'custom_text_form_filed.dart';

/// Read-only search field that opens the search tab when tapped.
class ContainerSearchWidget extends StatelessWidget {
  const ContainerSearchWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final hint = context.tr(LocaleKeys.searchWithBy3ly);
    return Semantics(
      button: true,
      label: hint,
      excludeSemantics: true,
      child: InkWell(
        onTap: () =>
            context.read<LayoutCubit>().changeBottomNav(LayoutTab.search),
        borderRadius: BorderRadius.circular(10),
        child: IgnorePointer(
          child: CustomTextFormField(
            readOnly: true,
            keyboardType: TextInputType.text,
            hintText: hint,
            prefixIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset(AppImages.search),
            ),
          ),
        ),
      ),
    );
  }
}
