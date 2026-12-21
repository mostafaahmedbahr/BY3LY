import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/wanted_repo.dart';
import '../view_model/wanted_details_cubit.dart';
import 'wanted_widgets/wanted_details_view_body.dart';

/// One wanted request with the ways to contact its owner.
class WantedDetailsView extends StatelessWidget {
  const WantedDetailsView({super.key, required this.wantedId});

  final int wantedId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          WantedDetailsCubit(getIt.get<WantedRepo>(), wantedId: wantedId)
            ..fetch(),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: premiumAppBar(
          title: context.tr(LocaleKeys.wantedDetails),
          icon: Icons.manage_search_rounded,
          titleSpacing: 0,
        ),
        body: const WantedDetailsViewBody(),
      ),
    );
  }
}
