import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/add_new_ad_cubit.dart';
import '../../view_model/add_new_ad_states.dart';
import 'dropdown_decoration.dart';
import 'dropdown_status_box.dart';

/// Governorate picker, fed by the shared [ChooseLocationCubit] (whose list
/// may still be loading when the form opens).
class CityDropdown extends StatelessWidget {
  const CityDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChooseLocationCubit, ChooseLocationStates>(
      builder: (context, locationState) {
        final cities = context.read<ChooseLocationCubit>().cities;
        if (locationState is CitiesLoadFailed) {
          return const _LoadFailedBox();
        }
        if (cities.isEmpty) {
          return DropdownStatusBox.loading(
            context.tr(LocaleKeys.loadingGovernorates),
          );
        }
        return BlocBuilder<AddNewAdCubit, AddNewAdStates>(
          builder: (context, _) {
            final cubit = context.read<AddNewAdCubit>();
            final hasCity = cities.any((c) => c.id == cubit.cityId);
            return DropdownButtonFormField<int>(
              key: ValueKey('city_${cubit.cityId}'),
              initialValue: hasCity ? cubit.cityId : null,
              items: [
                for (final city in cities)
                  DropdownMenuItem<int>(value: city.id, child: Text(city.name)),
              ],
              onChanged: (value) {
                if (value != null) cubit.selectCity(value);
              },
              decoration: dropdownDecoration(
                context,
                context.tr(LocaleKeys.city),
                prefix: const Icon(
                  Icons.location_city_outlined,
                  color: AppColors.mainColor,
                  size: 20,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _LoadFailedBox extends StatelessWidget {
  const _LoadFailedBox();

  @override
  Widget build(BuildContext context) {
    return DropdownStatusBox(
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.redColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr(LocaleKeys.governoratesLoadFailed),
              style: TextStyle(
                fontSize: 12,
                color: context.colors.textSecondary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => context.read<ChooseLocationCubit>().loadCities(),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(context.tr(LocaleKeys.retry)),
          ),
        ],
      ),
    );
  }
}
