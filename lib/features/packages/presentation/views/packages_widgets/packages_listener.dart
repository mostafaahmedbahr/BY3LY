import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/new_toast/toast.dart';
import '../../../../profile/presentation/view_model/profile_cubit.dart';
import '../../view_model/packages_cubit.dart';
import '../../view_model/packages_states.dart';

/// Reports checkout results on the packages page. The payment sheet and the
/// transfer page only close themselves on success; the toast and the
/// refresh happen here.
class PackagesListener extends StatelessWidget {
  const PackagesListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PackagesCubit, PackagesStates>(
      listenWhen: (previous, current) =>
          current is SubscribePackageSuccessState ||
          current is SubscribePackageErrorState,
      listener: (context, state) {
        if (state is SubscribePackageSuccessState) {
          Toast.showSuccessToast(
            msg: state.message.isNotEmpty
                ? state.message
                : context.tr(LocaleKeys.subscriptionSuccessful),
            context: context,
          );
          // Refresh both the packages and the shared profile: a wallet
          // checkout deducts the fee from the balance.
          context.read<PackagesCubit>().getPackages();
          context.read<ProfileCubit>().getProfile();
        } else if (state is SubscribePackageErrorState) {
          Toast.showErrorToast(msg: state.error, context: context);
        }
      },
      child: child,
    );
  }
}
