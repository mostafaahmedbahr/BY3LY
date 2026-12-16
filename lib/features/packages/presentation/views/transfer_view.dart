import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/PaymentBalance/data/validators/top_up_amount.dart';
import 'package:by3ly/features/PaymentBalance/presentation/view_model/wallet_cubit.dart';
import 'package:by3ly/features/PaymentBalance/presentation/view_model/wallet_states.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/packages_model.dart';
import '../view_model/packages_cubit.dart';
import '../view_model/packages_states.dart';
import 'packages_widgets/packages_app_bar.dart';
import 'transfer_widgets/receipt_picker.dart';
import 'transfer_widgets/transfer_confirm_button.dart';
import 'transfer_widgets/transfer_methods_list.dart';
import 'transfer_widgets/transfer_package_summary.dart';

/// One payment-methods page for both flows (same page, same look):
/// - Subscription mode ([package] set): transfer checkout for a package.
///   On success it pops back and the packages page refreshes.
/// - Wallet top-up mode ([topUpMode] true): amount + method + receipt,
///   posted to wallet/top-up. On success it pops back with `true` and the
///   wallet page refreshes the balance and the history.
///
/// Expects a [PackagesCubit] above it, and a [WalletCubit] in top-up mode.
class TransferView extends StatefulWidget {
  const TransferView({super.key, this.package, this.topUpMode = false})
    : assert(
        (package == null) == topUpMode,
        'Pass either package or topUpMode',
      );

  final Package? package;
  final bool topUpMode;

  @override
  State<TransferView> createState() => _TransferViewState();
}

class _TransferViewState extends State<TransferView> {
  final TextEditingController _amountController = TextEditingController();

  /// Optional transfer reference number (wallet top-up only), the same key
  /// the website posts.
  final TextEditingController _referenceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<PackagesCubit>()
      ..clearTransferForm()
      ..getPaymentMethods();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _showError(String message) =>
      Toast.showErrorToast(msg: message, context: context);

  /// Validates the form, then subscribes or tops up. Receipt and method are
  /// checked here so the user gets a clear message instead of a disabled
  /// button with no explanation.
  void _confirm() {
    final cubit = context.read<PackagesCubit>();
    if (!context.read<ProfileCubit>().paymentsEnabled) {
      _showError(context.tr(LocaleKeys.paymentsUnavailable));
      return;
    }
    final amount = _amountController.text.trim();
    if (widget.topUpMode) {
      // Positive, bounded and at most 2 decimals. The wallet cubit repeats
      // this check before any network call, so this one is purely for UX.
      final amountError = TopUpAmount.validate(amount);
      if (amountError != null) {
        _showError(WalletCubit.amountErrorMessage(amountError));
        return;
      }
    }
    final methodCode = cubit.selectedMethod?.code;
    if (methodCode == null) {
      _showError(context.tr(LocaleKeys.transferMethodRequired));
      return;
    }
    final receipt = cubit.receiptImage;
    if (receipt == null) {
      _showError(context.tr(LocaleKeys.receiptRequired));
      return;
    }

    if (widget.topUpMode) {
      final reference = _referenceController.text.trim();
      context.read<WalletCubit>().topUp(
        amount: amount,
        paymentMethod: methodCode,
        receiptPath: receipt.path,
        transferReference: reference.isEmpty ? null : reference,
      );
      return;
    }
    final packageId = widget.package?.id;
    if (packageId != null) cubit.checkoutWithTransfer(packageId: packageId);
  }

  @override
  Widget build(BuildContext context) {
    final topUpMode = widget.topUpMode;
    final scaffold = Scaffold(
      backgroundColor: context.colors.background,
      appBar: PackagesAppBar(
        title: topUpMode
            ? context.tr(LocaleKeys.topUpWallet)
            : context.tr(LocaleKeys.completeSubscription),
        icon: topUpMode
            ? Icons.account_balance_wallet_rounded
            : Icons.card_membership_rounded,
      ),
      body: BlocConsumer<PackagesCubit, PackagesStates>(
        // The packages page shows the toast and refreshes.
        listenWhen: (previous, current) =>
            current is SubscribePackageSuccessState,
        listener: (context, state) => Navigator.pop(context),
        builder: (context, state) {
          final cubit = context.read<PackagesCubit>();
          final packageId = widget.package?.id;
          final paying =
              !topUpMode &&
              packageId != null &&
              cubit.subscribingPackageId == packageId;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (topUpMode)
                  CustomTextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    hintText: context.tr(LocaleKeys.amountHint),
                  )
                else
                  TransferPackageSummary(package: widget.package),
                const SizedBox(height: 16),
                _SectionTitle(context.tr(LocaleKeys.chooseTransferMethod)),
                const SizedBox(height: 10),
                Expanded(child: TransferMethodsList(state: state)),
                const SizedBox(height: 12),
                ReceiptPicker(enabled: !paying),
                const SizedBox(height: 16),
                if (topUpMode) ...[
                  _ReferenceField(controller: _referenceController),
                  const SizedBox(height: 16),
                  BlocBuilder<WalletCubit, WalletStates>(
                    builder: (context, walletState) {
                      final walletPaying = walletState is TopUpSubmittingState;
                      return TransferConfirmButton(
                        loading: walletPaying,
                        label: context.tr(LocaleKeys.confirmTopUp),
                        onPressed: walletPaying ? null : _confirm,
                      );
                    },
                  ),
                ] else
                  TransferConfirmButton(
                    loading: paying,
                    label: context.tr(LocaleKeys.confirmSubscription),
                    onPressed: paying || packageId == null ? null : _confirm,
                  ),
              ],
            ),
          );
        },
      ),
    );
    if (!topUpMode) return scaffold;
    // Wallet mode: on success pop back with `true` so the wallet page
    // refreshes the balance and the history.
    return BlocListener<WalletCubit, WalletStates>(
      listener: (context, state) {
        if (state is TopUpSuccessState) {
          Toast.showSuccessToast(
            msg: state.message.isNotEmpty
                ? state.message
                : context.tr(LocaleKeys.subscriptionSuccessful),
            context: context,
          );
          Navigator.pop(context, true);
        } else if (state is TopUpErrorState) {
          Toast.showErrorToast(msg: state.error, context: context);
        }
      },
      child: scaffold,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: context.colors.text,
      ),
    );
  }
}

/// Optional transfer reference number, wallet top-up only.
class _ReferenceField extends StatelessWidget {
  const _ReferenceField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.transferReferenceOptional),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.colors.text,
          ),
        ),
        const SizedBox(height: 6),
        CustomTextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          hintText: context.tr(LocaleKeys.transferReferenceHint),
          prefixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(
              Icons.tag_rounded,
              color: AppColors.mainColor,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
