import 'package:by3ly/features/PaymentBalance/presentation/views/payment_and_balance_view.dart';
import 'package:flutter/material.dart';

/// Legacy entry point for "confirm payment".
///
/// The local receipt picker was retired: receipts are now uploaded from the
/// wallet top-up flow (`wallet/top-up`) and verified by the server, so this
/// screen simply renders [PaymentAndBalanceView].
class ConfirmPaymentView extends StatelessWidget {
  const ConfirmPaymentView({super.key});

  @override
  Widget build(BuildContext context) => const PaymentAndBalanceView();
}
