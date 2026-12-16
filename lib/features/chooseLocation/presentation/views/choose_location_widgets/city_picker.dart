import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/cities_centers_model.dart';
import '../../view_model/choose_location_cubit.dart';
import '../../view_model/choose_location_states.dart';
import 'location_picker_section.dart';

/// Governorate picker, with loading and retry states for the cities list.
class CityPicker extends StatelessWidget {
  const CityPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChooseLocationCubit, ChooseLocationStates>(
      builder: (context, state) {
        final cubit = context.read<ChooseLocationCubit>();
        if (cubit.cities.isEmpty) {
          return switch (state) {
            CitiesLoadFailed(:final message) => _CitiesLoadError(
              message: message,
              onRetry: cubit.loadCities,
            ),
            CitiesLoaded() => const SizedBox.shrink(),
            _ => const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: CustomLoading(),
            ),
          };
        }
        return LocationPickerSection<CityModel>(
          title: context.tr(LocaleKeys.governorate),
          options: cubit.cities,
          labelOf: (city) => city.name,
          selected: cubit.selectedCity,
          onSelected: cubit.selectCity,
          onChange: cubit.clearCity,
        );
      },
    );
  }
}

class _CitiesLoadError extends StatelessWidget {
  const _CitiesLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 36,
            color: AppColors.redColor,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(context.tr(LocaleKeys.retry)),
          ),
        ],
      ),
    );
  }
}
