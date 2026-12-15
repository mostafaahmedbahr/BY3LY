import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../packages/presentation/views/packages_widgets/packages_formatters.dart';
import '../../../../profile/presentation/view_model/profile_cubit.dart';
import '../../../../profile/presentation/view_model/profile_states.dart';

/// The balance from the shared profile, in EGP; a shimmer until the profile
/// has loaded.
class WalletBalanceAmount extends StatelessWidget {
  const WalletBalanceAmount({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileStates>(
      builder: (context, state) {
        final balance = context.read<ProfileCubit>().user?.walletBalance;
        if (balance == null) {
          return const Padding(
            padding: EdgeInsets.only(top: 2),
            child: SimmerLoading(height: 30, width: 130, raduis: 8),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatAmount(balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                height: 1.1,
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                context.tr(LocaleKeys.currencyEgp),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
