import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/wanted_repo.dart';
import '../view_model/wanted_cubit.dart';
import 'wanted_navigation.dart';
import 'wanted_widgets/wanted_list_view_body.dart';

/// All wanted requests with search and filters, or only the user's own
/// ([WantedListView.mine]).
class WantedListView extends StatelessWidget {
  const WantedListView({super.key}) : mine = false;

  const WantedListView.mine({super.key}) : mine = true;

  final bool mine;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WantedCubit(getIt.get<WantedRepo>(), mine: mine)..fetch(),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: premiumAppBar(
          title: context.tr(mine ? LocaleKeys.myWanted : LocaleKeys.wanted),
          icon: Icons.manage_search_rounded,
          titleSpacing: 0,
          actions: [
            if (!mine)
              IconButton(
                tooltip: context.tr(LocaleKeys.myWanted),
                icon: const Icon(Icons.assignment_ind_outlined),
                onPressed: () => WantedNavigation.openMine(context),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: mine ? 'add_wanted_mine' : 'add_wanted',
          onPressed: () => WantedNavigation.openAdd(context),
          backgroundColor: AppColors.mainColor,
          foregroundColor: AppColors.whiteColor,
          icon: const Icon(Icons.add),
          label: Text(context.tr(LocaleKeys.addWanted)),
        ),
        body: const WantedListViewBody(),
      ),
    );
  }
}
