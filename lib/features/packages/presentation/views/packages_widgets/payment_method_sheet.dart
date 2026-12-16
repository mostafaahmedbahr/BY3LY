import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:page_transition/page_transition.dart';

import '../../../../profile/presentation/view_model/profile_cubit.dart';
import '../../../data/models/packages_model.dart';
import '../../view_model/packages_cubit.dart';
import '../../view_model/packages_states.dart';
import '../transfer_view.dart';
import 'packages_formatters.dart';
import 'payment_option_tile.dart';

/// Bottom sheet shown on "Subscribe now": pay from the wallet, or go to the
/// transfer page.
Future<void> showPaymentMethodSheet(BuildContext context, Package package) {
  if (!context.read<ProfileCubit>().paymentsEnabled) {
    Toast.showErrorToast(
      msg: context.tr(LocaleKeys.paymentsUnavailable),
      context: context,
    );
    return Future.value();
  }
  // The sheet is a new route above the page's BlocProvider, so the cubit is
  // passed explicitly to keep it visible inside the sheet.
  final packagesCubit = context.read<PackagesCubit>();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider.value(
      value: packagesCubit,
      child: PaymentMethodSheet(package: package),
    ),
  );
}

class PaymentMethodSheet extends StatelessWidget {
  const PaymentMethodSheet({super.key, required this.package});

  final Package package;

  void _openTransfer(BuildContext context, PackagesCubit cubit) {
    Navigator.pop(context);
    Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: BlocProvider.value(
          value: cubit,
          child: TransferView(package: package),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PackagesCubit>();
    final balance = context.read<ProfileCubit>().user?.walletBalance;
    return BlocConsumer<PackagesCubit, PackagesStates>(
      // On success just close: the packages page shows the toast and
      // refreshes.
      listenWhen: (previous, current) =>
          current is SubscribePackageSuccessState,
      listener: (context, state) => Navigator.pop(context),
      builder: (context, state) {
        final paying = cubit.subscribingPackageId == package.id;
        final packageId = package.id;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.colors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${context.tr(LocaleKeys.subscribeTo)} ${package.name ?? ''}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(LocaleKeys.choosePaymentMethod),
                  style: TextStyle(
                    fontSize: 13,
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                PaymentOptionTile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: context.tr(LocaleKeys.wallet),
                  subtitle:
                      '${context.tr(LocaleKeys.availableBalance)}: '
                      '${formatAmount(balance)} '
                      '${context.tr(LocaleKeys.currencyEgp)}',
                  loading: paying,
                  onTap: paying || packageId == null
                      ? null
                      : () => cubit.checkoutWithWallet(packageId: packageId),
                ),
                const SizedBox(height: 12),
                PaymentOptionTile(
                  icon: Icons.swap_horiz_rounded,
                  title: context.tr(LocaleKeys.bankTransfer),
                  subtitle: context.tr(LocaleKeys.bankTransferSubtitle),
                  onTap: paying ? null : () => _openTransfer(context, cubit),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
