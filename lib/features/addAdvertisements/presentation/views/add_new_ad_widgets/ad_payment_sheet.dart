import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/packages/presentation/view_model/packages_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/ad_publishing_settings_model.dart';
import '../../../data/models/ad_request.dart';
import '../../view_model/add_new_ad_cubit.dart';
import '../../view_model/add_new_ad_states.dart';
import 'payment_fee_card.dart';
import 'payment_option_tile.dart';
import 'payment_settings_error.dart';
import 'payment_sheet_header.dart';
import 'transfer_form.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo.dart';

/// Payment step for a new ad once the package / free ads ran out: the
/// publishing fee, then the wallet (when the balance covers it) or a
/// transfer with its receipt. Does nothing while payments are off.
///
/// Pays through [cubit], or the [AddNewAdCubit] above [context].
Future<void> showAdPaymentSheet(BuildContext context, {AddNewAdCubit? cubit}) {
  if (!context.read<ProfileCubit>().paymentsEnabled) return Future.value();
  final adCubit = cubit ?? context.read<AddNewAdCubit>();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: adCubit),
        BlocProvider(
          create: (_) =>
              PackagesCubit(getIt.get<PackagesRepo>())..getPaymentMethods(),
        ),
      ],
      child: const AdPaymentSheetBody(),
    ),
  );
}

enum _SettingsStatus { loading, failed, loaded }

class AdPaymentSheetBody extends StatefulWidget {
  const AdPaymentSheetBody({super.key});

  @override
  State<AdPaymentSheetBody> createState() => _AdPaymentSheetBodyState();
}

class _AdPaymentSheetBodyState extends State<AdPaymentSheetBody> {
  _SettingsStatus _status = _SettingsStatus.loading;
  AdPublishingSettingsModel? _settings;

  /// The transfer form is expanded.
  bool _showTransfer = false;

  /// Optional transfer reference number.
  final _referenceCon = TextEditingController();

  AddNewAdCubit get _adCubit => context.read<AddNewAdCubit>();

  bool get _paymentsEnabled => context.read<ProfileCubit>().paymentsEnabled;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _referenceCon.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    if (_status != _SettingsStatus.loading) {
      setState(() => _status = _SettingsStatus.loading);
    }
    final result = await _adCubit.loadPublishingSettings();
    if (!mounted) return;
    result.fold((_) => setState(() => _status = _SettingsStatus.failed), (
      settings,
    ) {
      setState(() {
        _status = _SettingsStatus.loaded;
        _settings = settings;
      });
      // No fee configured: nothing to pay, publish right away.
      if (settings.isFree) _adCubit.submit();
    });
  }

  void _showError(String message) =>
      Toast.showErrorToast(msg: message, context: context);

  void _payWithWallet({required bool walletCoversFee}) {
    if (!_paymentsEnabled) return;
    if (!walletCoversFee) {
      _showError(context.tr(LocaleKeys.walletInsufficient));
      return;
    }
    _adCubit.submit(payment: const AdPayment.wallet());
  }

  void _payWithTransfer() {
    if (!_paymentsEnabled || _adCubit.isSubmitting) return;
    final payCubit = context.read<PackagesCubit>();
    final code = payCubit.selectedMethod?.code;
    final receipt = payCubit.receiptImage;
    if (code == null) {
      _showError(context.tr(LocaleKeys.transferMethodRequired));
      return;
    }
    if (receipt == null) {
      _showError(context.tr(LocaleKeys.receiptRequired));
      return;
    }
    final reference = _referenceCon.text.trim();
    _adCubit.submit(
      payment: AdPayment.transfer(
        method: code,
        receiptPath: receipt.path,
        transferReference: reference.isEmpty ? null : reference,
      ),
    );
  }

  void _onStateChanged(BuildContext context, AddNewAdStates state) {
    switch (state) {
      // Close only the sheet; the page shows the toast and pops itself.
      case AddNewAdSuccessState():
        Navigator.pop(context);
      // The sheet covers the page's snackbars, so toast instead.
      case AddNewAdPaymentRequiredState(:final message) ||
          AddNewAdErrorState(:final message):
        _showError(message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddNewAdCubit, AddNewAdStates>(
      listener: _onStateChanged,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          // Never cover the whole screen (with the keyboard open, say), so
          // the barrier and the close button stay reachable.
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 14,
              bottom: MediaQuery.viewInsetsOf(context).bottom + 14,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PaymentSheetHeader(),
                  const SizedBox(height: 16),
                  ...switch (_status) {
                    _SettingsStatus.loading => const [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: CustomLoading(),
                      ),
                    ],
                    _SettingsStatus.failed => [
                      PaymentSettingsError(onRetry: _loadSettings),
                    ],
                    _SettingsStatus.loaded => _paymentOptions(context),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _paymentOptions(BuildContext context) {
    final balance = context.read<ProfileCubit>().user?.walletBalance;
    final fee = _settings?.price ?? 0;
    final walletCoversFee = (balance ?? 0) >= fee;
    // The currency follows the app language ("ج.م" / "EGP").
    final currency = context.tr(LocaleKeys.currencyEgp);
    return [
      PaymentFeeCard(
        feeLabel: '${formatAmount(fee)} $currency',
        balanceLabel: '${formatAmount(balance)} $currency',
      ),
      const SizedBox(height: 16),
      BlocBuilder<AddNewAdCubit, AddNewAdStates>(
        builder: (context, state) {
          final submitting = state is AddNewAdSubmittingState;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PaymentOptionTile(
                icon: Icons.account_balance_wallet_outlined,
                title: context.tr(LocaleKeys.by3lyWallet),
                subtitle: walletCoversFee
                    ? context.tr(
                        LocaleKeys.walletDebitNotice,
                        args: [_settings?.priceLabel ?? ''],
                      )
                    : context.tr(LocaleKeys.walletInsufficient),
                enabled: walletCoversFee,
                trailing: submitting && !_showTransfer
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.mainColor,
                        ),
                      )
                    : Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: context.colors.textSecondary,
                      ),
                onTap: submitting
                    ? null
                    : () => _payWithWallet(walletCoversFee: walletCoversFee),
              ),
              const SizedBox(height: 12),
              PaymentOptionTile(
                icon: Icons.swap_horiz_rounded,
                title: context.tr(LocaleKeys.bankTransfer),
                subtitle: context.tr(LocaleKeys.bankTransferSubtitle),
                expanded: _showTransfer,
                trailing: Icon(
                  _showTransfer
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: AppColors.mainColor,
                ),
                onTap: submitting
                    ? null
                    : () => setState(() => _showTransfer = !_showTransfer),
              ),
              if (_showTransfer) ...[
                const SizedBox(height: 12),
                TransferForm(
                  submitting: submitting,
                  referenceController: _referenceCon,
                  onConfirm: _payWithTransfer,
                ),
              ],
            ],
          );
        },
      ),
    ];
  }
}
