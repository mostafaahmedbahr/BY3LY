import 'package:by3ly/features/PaymentBalance/presentation/views/payment_and_balance_view.dart';
import 'package:flutter/material.dart';

/// Legacy entry point for "add balance".
///
/// Manual deposits (hardcoded Instapay / Vodafone Cash details) were retired:
/// every top-up now goes through the server-verified wallet flow, so this
/// screen simply renders [PaymentAndBalanceView].
class AddBalanceView extends StatelessWidget {
  const AddBalanceView({super.key});

  @override
  Widget build(BuildContext context) => const PaymentAndBalanceView();
}
