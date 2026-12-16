import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shown in place of the wallet while the server payment flag is off.
class PaymentsUnavailableView extends StatelessWidget {
  const PaymentsUnavailableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.tr(LocaleKeys.paymentsUnavailable),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: context.colors.textSecondary),
          ),
        ),
      ),
    );
  }
}
