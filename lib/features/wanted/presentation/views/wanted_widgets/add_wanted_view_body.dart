import 'package:by3ly/core/general_models/json_value.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_cubit.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/ad_form_labels.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/form_card.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/form_field_icon.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/premium_cta_button.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/steps/category_step.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/steps/images_step.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/steps/location_step.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_states.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/add_wanted_cubit.dart';

/// The request form on one page, reusing the ad form's fields.
class AddWantedViewBody extends StatefulWidget {
  const AddWantedViewBody({super.key});

  @override
  State<AddWantedViewBody> createState() => _AddWantedViewBodyState();
}

class _AddWantedViewBodyState extends State<AddWantedViewBody> {
  /// Provided as its base type for the reused ad form fields.
  AddWantedCubit get _cubit => context.read<AddNewAdCubit>() as AddWantedCubit;

  @override
  void initState() {
    super.initState();
    // Governorates load at app start; refetch only if that failed.
    final locationCubit = context.read<ChooseLocationCubit>();
    if (locationCubit.cities.isEmpty && locationCubit.state is! CitiesLoading) {
      locationCubit.loadCities();
    }
    final user = context.read<ProfileCubit>().user;
    _cubit.initLocation(
      defaultCityId: jsonInt(user?.cityId),
      defaultCenterId: jsonInt(user?.centerId),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _submit() {
    final cubit = _cubit;
    final error = cubit.validate();
    if (error != null) return _showMessage(error.message(context));
    cubit.submitWanted();
  }

  void _onStateChanged(BuildContext context, AddNewAdStates state) {
    switch (state) {
      case AddNewAdSuccessState(:final message):
        Toast.showSuccessToast(
          context: context,
          msg: (message?.trim().isNotEmpty ?? false)
              ? message!
              : context.tr(LocaleKeys.publishWanted),
        );
        Navigator.pop(context);
      case AddNewAdErrorState(:final message):
        _showMessage(message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    return BlocListener<AddNewAdCubit, AddNewAdStates>(
      listener: _onStateChanged,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  children: [
                    FormCard(
                      step: '1',
                      title: context.tr(LocaleKeys.wantedWhat),
                      child: Column(
                        children: [
                          CustomTextFormField(
                            controller: cubit.nameCon,
                            labelText: context.tr(LocaleKeys.wantedTitle),
                            prefixIcon: const FormFieldIcon(
                              Icons.title_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CustomTextFormField(
                            controller: cubit.descCon,
                            keyboardType: TextInputType.multiline,
                            maxLines: 4,
                            labelText: context.tr(LocaleKeys.wantedDescription),
                            prefixIcon: const FormFieldIcon(
                              Icons.description_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FormCard(
                      step: '2',
                      title: context.tr(LocaleKeys.category),
                      child: const CategoryStep(),
                    ),
                    FormCard(
                      step: '3',
                      title: context.tr(LocaleKeys.place),
                      child: const LocationStep(),
                    ),
                    FormCard(
                      step: '4',
                      title: context.tr(LocaleKeys.wantedImages),
                      child: const ImagesStep(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: BlocBuilder<AddNewAdCubit, AddNewAdStates>(
                builder: (context, state) => PremiumCtaButton(
                  submitting: state is AddNewAdSubmittingState,
                  label: context.tr(LocaleKeys.publishWanted),
                  icon: Icons.send_rounded,
                  onPressed: _submit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
