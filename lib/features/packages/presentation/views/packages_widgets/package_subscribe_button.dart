import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/shared_widgets/custom_button.dart';
import '../../../../profile/presentation/view_model/profile_cubit.dart';
import '../../../../profile/presentation/view_model/profile_states.dart';
import '../../../data/models/packages_model.dart';
import 'payment_method_sheet.dart';

/// "Subscribe now", or "Renew" on the user's own package. Hidden while
/// payments are disabled.
class PackageSubscribeButton extends StatelessWidget {
  const PackageSubscribeButton({super.key, required this.package});

  final Package package;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileStates>(
      builder: (context, state) {
        if (!context.read<ProfileCubit>().paymentsEnabled) {
          return const SizedBox.shrink();
        }
        return CustomButton(
          btnText: Text(
            package.isSubscribed == true
                ? context.tr(LocaleKeys.renewSubscription)
                : context.tr(LocaleKeys.subscribeNow),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          onPressed: () => showPaymentMethodSheet(context, package),
        );
      },
    );
  }
}
