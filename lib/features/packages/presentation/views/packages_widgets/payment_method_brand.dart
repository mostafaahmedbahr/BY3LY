import 'package:flutter/material.dart';

import '../../../../../core/utils/app_colors/app_colors.dart';
import '../../../data/models/payment_methods_model.dart';
import 'brand_logo.dart';

/// Brand identity per payment method (matched by code/name).
class PaymentMethodBrand {
  const PaymentMethodBrand(
    this.color,
    this.icon, [
    this.kind = BrandLogoKind.generic,
  ]);
  final Color color;
  final IconData icon;
  final BrandLogoKind kind;
}

PaymentMethodBrand brandForPaymentMethod(PaymentMethod method) {
  final text = '${method.code ?? ''} ${method.name ?? ''}'.toLowerCase();
  if (text.contains('vodafone') || text.contains('فودافون')) {
    return const PaymentMethodBrand(
      Color(0xffE60000),
      Icons.smartphone_rounded,
      BrandLogoKind.vodafone,
    );
  }
  if (text.contains('orange') ||
      text.contains('اورنج') ||
      text.contains('أورانج')) {
    return const PaymentMethodBrand(
      Color(0xffFF7900),
      Icons.smartphone_rounded,
    );
  }
  if (text.contains('etisalat') ||
      text.contains('اتصالات') ||
      text.contains('e&') ||
      text.contains('إي_اند')) {
    return const PaymentMethodBrand(
      Colors.black,
      Icons.smartphone_rounded,
      BrandLogoKind.etisalat,
    );
  }
  if (text.contains('instapay') ||
      text.contains('انستا') ||
      text.contains('insta_pay')) {
    return const PaymentMethodBrand(
      Color(0xff5B2C86),
      Icons.bolt_rounded,
      BrandLogoKind.instapay,
    );
  }
  if (text.contains('fawry') || text.contains('فوري')) {
    return const PaymentMethodBrand(
      Color(0xffB8860B),
      Icons.storefront_rounded,
    );
  }
  if (text.contains('bank') ||
      text.contains('بنك') ||
      text.contains('iban') ||
      text.contains('حساب بنكي')) {
    return const PaymentMethodBrand(
      Color(0xff1B3A6B),
      Icons.account_balance_rounded,
    );
  }
  if (text.contains('wallet') || text.contains('محفظ')) {
    return const PaymentMethodBrand(
      AppColors.mainColor,
      Icons.account_balance_wallet_rounded,
    );
  }
  if (text.contains('cash') || text.contains('كاش')) {
    return const PaymentMethodBrand(Color(0xff2E7D32), Icons.payments_rounded);
  }
  return const PaymentMethodBrand(
    AppColors.mainColor,
    Icons.swap_horiz_rounded,
  );
}
