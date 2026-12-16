import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/wallet_history_model.dart';

/// Orange used for transactions that are still under review.
const Color walletPendingColor = Color(0xffE8930C);

/// Green used for approved transactions.
const Color walletApprovedColor = Color(0xff1B9E4B);

/// The localized name of a payment method code; the raw code when it is
/// not a known one.
String paymentMethodName(BuildContext context, String? code) {
  final value = (code ?? '').trim();
  return switch (value.toLowerCase()) {
    'vodafone_cash' => context.tr(LocaleKeys.payVodafoneCash),
    'etisalat_cash' => context.tr(LocaleKeys.payEtisalatCash),
    'orange_cash' || 'orange_money' => context.tr(LocaleKeys.payOrangeCash),
    'instapay' => context.tr(LocaleKeys.payInstapay),
    'bank' || 'bank_transfer' => context.tr(LocaleKeys.payBankTransfer),
    'wallet' => context.tr(LocaleKeys.payWallet),
    'fawry' => context.tr(LocaleKeys.payFawry),
    _ => value,
  };
}

extension WalletTransactionStatusUi on WalletTransactionStatus {
  Color color(BuildContext context) => switch (this) {
    WalletTransactionStatus.approved => walletApprovedColor,
    WalletTransactionStatus.rejected => AppColors.redColor,
    WalletTransactionStatus.pending => walletPendingColor,
    WalletTransactionStatus.unknown => context.colors.textSecondary,
  };

  /// The localized status name; null for [WalletTransactionStatus.unknown],
  /// where the server's own label is shown instead.
  String? label(BuildContext context) => switch (this) {
    WalletTransactionStatus.approved => context.tr(LocaleKeys.statusApproved),
    WalletTransactionStatus.rejected => context.tr(LocaleKeys.statusRejected),
    WalletTransactionStatus.pending => context.tr(LocaleKeys.statusPending),
    WalletTransactionStatus.unknown => null,
  };
}

extension WalletHistoryItemUi on WalletHistoryItem {
  /// Arrow and amount color: red when rejected, orange while under review,
  /// otherwise green-ish for money in and red for money out.
  Color get accentColor => switch (transactionStatus) {
    WalletTransactionStatus.rejected => AppColors.redColor,
    WalletTransactionStatus.pending => walletPendingColor,
    _ => isCredit ? AppColors.mainColor : AppColors.redColor,
  };

  /// Up for deposits, down for debits and rejected deposits.
  bool get pointsUp =>
      isCredit && transactionStatus != WalletTransactionStatus.rejected;

  /// The server's type label, or "Deposit" / "Debit".
  String title(BuildContext context) {
    final label = typeLabel?.trim() ?? '';
    if (label.isNotEmpty) return label;
    return context.tr(isCredit ? LocaleKeys.deposit : LocaleKeys.debit);
  }
}
