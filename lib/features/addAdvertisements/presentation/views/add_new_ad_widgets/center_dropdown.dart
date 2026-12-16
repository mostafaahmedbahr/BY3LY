import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/chooseLocation/data/models/cities_centers_model.dart';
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

/// Center / district picker: only the centers of the chosen governorate.
class CenterDropdown extends StatelessWidget {
  const CenterDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChooseLocationCubit, ChooseLocationStates>(
      builder: (context, locationState) {
        final cities = context.read<ChooseLocationCubit>().cities;
        if (cities.isEmpty && locationState is! CitiesLoadFailed) {
          return DropdownStatusBox.loading(
            context.tr(LocaleKeys.loadingCenters),
          );
        }
        return BlocBuilder<AddNewAdCubit, AddNewAdStates>(
          builder: (context, _) {
            final cubit = context.read<AddNewAdCubit>();
            final centers = <CenterModel>[
              for (final city in cities)
                if (city.id == cubit.cityId) ...city.centers,
            ];
            final decoration = dropdownDecoration(
              context,
              context.tr(LocaleKeys.center),
              prefix: const Icon(
                Icons.my_location_outlined,
                color: AppColors.mainColor,
                size: 20,
              ),
            );
            if (centers.isEmpty) {
              return DropdownButtonFormField<int>(
                items: const [],
                onChanged: null,
                decoration: decoration,
              );
            }
            final hasCenter = centers.any((c) => c.id == cubit.centerId);
            return DropdownButtonFormField<int>(
              key: ValueKey('center_${cubit.cityId}_${cubit.centerId}'),
              initialValue: hasCenter ? cubit.centerId : null,
              items: [
                for (final center in centers)
                  DropdownMenuItem<int>(
                    value: center.id,
                    child: Text(center.name),
                  ),
              ],
              onChanged: cubit.selectCenter,
              decoration: decoration,
            );
          },
        );
      },
    );
  }
}
