import 'package:by3ly/features/PaymentBalance/presentation/views/payment_and_balance_view.dart';
import 'package:by3ly/features/compare/presentation/views/compare_view.dart';
import 'package:by3ly/features/fav/presentation/views/fav_view.dart';
import 'package:by3ly/features/wanted/presentation/views/wanted_list_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/profile_cubit.dart';
import '../../view_model/profile_states.dart';
import 'profile_navigation.dart';
import 'profile_quick_action.dart';
import 'profile_section_card.dart';

/// One row of shortcuts: payment & balance, favourites, comparison,
/// my wanted requests.
class ProfileQuickActions extends StatelessWidget {
  const ProfileQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          // Hidden by the server-controlled payment switch.
          BlocSelector<ProfileCubit, ProfileStates, bool>(
            selector: (_) => context.read<ProfileCubit>().paymentsEnabled,
            builder: (context, paymentsEnabled) => paymentsEnabled
                ? ProfileQuickAction(
                    icon: CupertinoIcons.money_pound_circle,
                    label: context.tr(LocaleKeys.paymentAndBalance),
                    onTap: () =>
                        pushProfilePage(context, const PaymentAndBalanceView()),
                  )
                : const SizedBox.shrink(),
          ),
          ProfileQuickAction(
            icon: CupertinoIcons.heart_fill,
            label: context.tr(LocaleKeys.favorite),
            onTap: () => pushProfilePage(context, const FavView()),
          ),
          ProfileQuickAction(
            icon: CupertinoIcons.square_split_2x2_fill,
            label: context.tr(LocaleKeys.comparison),
            onTap: () => pushProfilePage(context, const CompareView()),
          ),
          ProfileQuickAction(
            icon: CupertinoIcons.search_circle_fill,
            label: context.tr(LocaleKeys.myWanted),
            onTap: () => pushProfilePage(context, const WantedListView.mine()),
          ),
        ],
      ),
    );
  }
}
