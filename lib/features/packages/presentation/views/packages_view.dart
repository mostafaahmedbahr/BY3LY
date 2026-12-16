import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/packages_cubit.dart';
import 'packages_widgets/packages_app_bar.dart';
import 'packages_widgets/packages_listener.dart';
import 'packages_widgets/packages_view_body.dart';

/// Subscription packages screen. Expects a [PackagesCubit] above it.
///
/// Pops with `true` only when a purchase happened on this visit, so the
/// caller (My Ads) can skip a pointless refresh on a plain back.
class PackagesView extends StatelessWidget {
  const PackagesView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(
          context,
          context.read<PackagesCubit>().purchasedThisVisit,
        );
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: PackagesAppBar(
          title: context.tr(LocaleKeys.packages),
          icon: Icons.card_membership_rounded,
          framedIcon: true,
        ),
        body: const PackagesListener(child: PackagesViewBody()),
      ),
    );
  }
}
