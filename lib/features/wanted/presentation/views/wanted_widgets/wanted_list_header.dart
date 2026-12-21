import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/features/productsFilter/data/models/products_filter.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_sheet.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/active_filter_chips.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/products_filter_button.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../view_model/wanted_cubit.dart';
import '../../view_model/wanted_states.dart';

/// Server-side search box, the filter button and the active filter chips.
class WantedListHeader extends StatelessWidget {
  const WantedListHeader({super.key});

  Future<void> _openFilter(BuildContext context, ProductsFilter filter) async {
    final picked = await showProductsFilterSheet(
      context: context,
      initial: filter,
      categoryAndPlaceOnly: true,
    );
    if (picked != null && context.mounted) {
      context.read<WantedCubit>().applyFilter(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WantedCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: BlocSelector<WantedCubit, WantedState, ProductsFilter>(
        selector: (state) => state.filter,
        builder: (context, filter) => Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    keyboardType: TextInputType.text,
                    hintText: context.tr(LocaleKeys.searchWanted),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(8),
                      child: SvgPicture.asset(AppImages.search),
                    ),
                    onChanged: cubit.search,
                  ),
                ),
                const SizedBox(width: 10),
                ProductsFilterButton(
                  filter: filter,
                  onPressed: () => _openFilter(context, filter),
                ),
              ],
            ),
            if (!filter.isEmpty) ...[
              const SizedBox(height: 10),
              ActiveFilterChips(filter: filter, onChanged: cubit.applyFilter),
            ],
          ],
        ),
      ),
    );
  }
}
