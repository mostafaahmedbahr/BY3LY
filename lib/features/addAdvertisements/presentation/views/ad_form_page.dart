import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_cubit.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/features/packages/presentation/view_model/packages_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/ad_form_step.dart';
import '../view_model/add_new_ad_cubit.dart';
import 'add_new_ad_widgets/add_new_ad_view_body.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo.dart';

/// The add / edit ad screen: creates an ad, or edits [adToEdit].
/// Pops with `true` once the ad is saved.
class AdFormPage extends StatelessWidget {
  const AdFormPage({super.key, this.adToEdit, this.initialStep});

  final Ads? adToEdit;
  final AdFormStep? initialStep;

  bool get _isEdit => adToEdit != null;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AddNewAdCubit(getIt.get<AddAdvertisementsRepos>()),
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
        // A new ad is deducted from the package's `remaining_ads`, so the
        // packages are refetched after publishing. Editing costs nothing.
        if (!_isEdit)
          BlocProvider(create: (_) => PackagesCubit(getIt.get<PackagesRepo>())),
      ],
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: premiumAppBar(
          title: context.tr(_isEdit ? LocaleKeys.editAd : LocaleKeys.addNewAd),
          icon: _isEdit ? Icons.edit_note_rounded : Icons.campaign_rounded,
        ),
        body: AddNewAdViewBody(adToEdit: adToEdit, initialStep: initialStep),
      ),
    );
  }
}
