import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_cubit.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_cubit.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/wanted_repo.dart';
import '../view_model/add_wanted_cubit.dart';
import 'wanted_widgets/add_wanted_view_body.dart';

/// Posts a free wanted request.
class AddWantedView extends StatelessWidget {
  const AddWantedView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Provided as AddNewAdCubit: the reused ad form fields read it.
        BlocProvider<AddNewAdCubit>(
          create: (_) => AddWantedCubit(
            getIt.get<WantedRepo>(),
            getIt.get<AddAdvertisementsRepos>(),
          ),
        ),
        BlocProvider(
          create: (_) =>
              AllCategoriesCubit(getIt.get<AllCategoriesRepo>())
                ..getAllCategories(),
        ),
        BlocProvider(
          create: (_) =>
              AllSubCategoriesCubit(getIt.get<AllSubCategoriesRepo>()),
        ),
      ],
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: premiumAppBar(
          title: context.tr(LocaleKeys.addWanted),
          icon: Icons.manage_search_rounded,
          titleSpacing: 0,
        ),
        body: const AddWantedViewBody(),
      ),
    );
  }
}
