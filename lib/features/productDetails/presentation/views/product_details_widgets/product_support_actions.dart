import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/howToMakePurchase/presentation/views/how_to_make_purchase_view.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/reportProduct/presentation/views/report_the_product_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:page_transition/page_transition.dart';

import 'product_outline_action.dart';

/// "How to purchase" (only while payments are enabled) and "report".
class ProductSupportActions extends StatelessWidget {
  const ProductSupportActions({
    super.key,
    required this.productId,
    required this.sellerId,
  });

  final int? productId;
  final int? sellerId;

  @override
  Widget build(BuildContext context) {
    final paymentsEnabled = context.watch<ProfileCubit>().paymentsEnabled;
    return Column(
      children: [
        // Purchase instructions are payment-related too.
        if (paymentsEnabled) ...[
          ProductOutlineAction(
            icon: Icons.shopping_cart_outlined,
            label: context.tr(LocaleKeys.howToPurchase),
            onTap: () => _open(context, const HowToMakePurchaseView()),
          ),
          const CustomSizedBox(height: 10),
        ],
        ProductOutlineAction(
          icon: Icons.flag_rounded,
          label: context.tr(LocaleKeys.reportingAndSupport),
          onTap: () async {
            if (!await GuestGuard.requireLogin(context)) return;
            if (!context.mounted) return;
            _open(
              context,
              ReportTheProductView(productId: productId, sellerId: sellerId),
            );
          },
        ),
      ],
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageTransition(type: PageTransitionType.fade, child: page),
    );
  }
}
