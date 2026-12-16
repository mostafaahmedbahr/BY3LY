import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/wallet_cubit.dart';
import '../../view_model/wallet_states.dart';
import 'wallet_history_list.dart';

/// "Previous activities": the history list, or its error with a retry.
class WalletHistorySection extends StatelessWidget {
  const WalletHistorySection({super.key, required this.state});

  final WalletStates state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WalletCubit>();
    final state = this.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.previousActivities),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.1,
            color: context.colors.text,
          ),
        ),
        const SizedBox(height: 10),
        if (state is GetWalletHistoryErrorState)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: CustomErrorWidget(
              error: state.error,
              onTap: cubit.getHistory,
            ),
          )
        else
          WalletHistoryList(items: cubit.history),
      ],
    );
  }
}
