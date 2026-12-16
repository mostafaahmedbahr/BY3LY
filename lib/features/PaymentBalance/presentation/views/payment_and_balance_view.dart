import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../packages/presentation/view_model/packages_cubit.dart';
import '../../../packages/presentation/views/packages_widgets/packages_app_bar.dart';
import '../../../profile/presentation/view_model/profile_cubit.dart';
import '../view_model/wallet_cubit.dart';
import 'payment_balance_widgets/payment_and_balance_view_body.dart';
import 'payment_balance_widgets/payments_unavailable_view.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo.dart';
import 'package:by3ly/features/PaymentBalance/data/repos/wallet_repo.dart';

/// The wallet screen: balance, current package and the top-up history.
///
/// Provides its own [WalletCubit] and [PackagesCubit] (the latter for the
/// current package card); the balance comes from the shared [ProfileCubit].
class PaymentAndBalanceView extends StatelessWidget {
  const PaymentAndBalanceView({super.key});

  @override
  Widget build(BuildContext context) {
    // The whole payment/balance area is hidden with the server flag.
    if (!context.watch<ProfileCubit>().paymentsEnabled) {
      return const PaymentsUnavailableView();
    }
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: PackagesAppBar(
        title: context.tr(LocaleKeys.paymentAndBalance),
        icon: Icons.account_balance_wallet_rounded,
        framedIcon: true,
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => WalletCubit(getIt.get<WalletRepo>())..getHistory(),
          ),
          BlocProvider(
            create: (_) =>
                PackagesCubit(getIt.get<PackagesRepo>())..getPackages(),
          ),
        ],
        child: const PaymentAndBalanceViewBody(),
      ),
    );
  }
}
