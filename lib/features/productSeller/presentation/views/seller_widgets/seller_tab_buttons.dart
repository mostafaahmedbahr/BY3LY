import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/product_seller_cubit.dart';
import '../../view_model/product_seller_states.dart';
import 'seller_tab_pill.dart';

/// One pill per [SellerTab]; tapping one selects it.
class SellerTabButtons extends StatelessWidget {
  const SellerTabButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductSellerCubit, ProductSellerStates>(
      buildWhen: (_, state) => state is SellerTabChangedState,
      builder: (context, state) {
        final cubit = context.read<ProductSellerCubit>();
        return Row(
          children: [
            for (final tab in SellerTab.values) ...[
              if (tab != SellerTab.values.first) const SizedBox(width: 8),
              Expanded(
                child: SellerTabPill(
                  label: context.tr(tab.labelKey),
                  isActive: cubit.selectedTab == tab,
                  onTap: () => cubit.selectTab(tab),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
