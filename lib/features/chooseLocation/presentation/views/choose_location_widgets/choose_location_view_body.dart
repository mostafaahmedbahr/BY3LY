import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_nav/new_app_nav.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../layout/presentation/views/layout_view.dart';
import '../../view_model/choose_location_cubit.dart';
import '../../view_model/choose_location_states.dart';
import 'brand_logo_header.dart';
import 'center_picker.dart';
import 'choose_location_button.dart';
import 'city_picker.dart';

/// Logo → headline → governorate picker → center picker (once a governorate
/// is chosen) → confirm button.
class ChooseLocationViewBody extends StatelessWidget {
  const ChooseLocationViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChooseLocationCubit, ChooseLocationStates>(
      listenWhen: (_, state) =>
          state is SaveLocationSuccess || state is SaveLocationFailure,
      listener: _onSaveResult,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          top: false,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const BrandLogoHeader(),
                  const SizedBox(height: 16),
                  Text(
                    context.tr(LocaleKeys.selectYourGeographicLocation),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                      color: context.colors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(
                      LocaleKeys.selectYourGovernorateFromTheFollowingList,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 40),
                  const CityPicker(),
                  const CenterPicker(),
                  const ChooseLocationButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSaveResult(BuildContext context, ChooseLocationStates state) {
    switch (state) {
      case SaveLocationSuccess(:final response):
        final message = response.message;
        if (message != null && message.isNotEmpty) {
          Toast.showSuccessToast(context: context, msg: message);
        }
        // Before navigating: this context is gone once the route is replaced.
        context.read<ProfileCubit>().getProfile();
        NewAppNav.customNavigator(
          context: context,
          screen: const LayoutView(),
          finish: true,
        );
      case SaveLocationFailure(:final message):
        Toast.showErrorToast(context: context, msg: message);
      default:
        break;
    }
  }
}
