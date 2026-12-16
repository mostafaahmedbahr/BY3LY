import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'report_product_widgets/report_product_view_body.dart';

/// Report screen. With [sellerId] and [productId] it reports that ad;
/// with either missing it sends a general complaint.
class ReportTheProductView extends StatelessWidget {
  const ReportTheProductView({super.key, this.sellerId, this.productId});

  final int? sellerId;
  final int? productId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: premiumAppBar(
        title: context.tr(LocaleKeys.reportProduct),
        icon: Icons.flag_rounded,
        titleSpacing: 0,
      ),
      body: ReportProductViewBody(sellerId: sellerId, productId: productId),
    );
  }
}
