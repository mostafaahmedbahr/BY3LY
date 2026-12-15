import 'package:by3ly/features/chooseLocation/data/models/cities_centers_model.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'filter_field_parts.dart';

/// Governorate and center dropdowns side by side, from the shared cities
/// list. Listens to [ChooseLocationCubit] so the dropdowns appear as soon
/// as the data arrives — no need to reopen the sheet.
class FilterPlaceFields extends StatelessWidget {
  const FilterPlaceFields({
    super.key,
    required this.cityId,
    required this.centerId,
    required this.onCityChanged,
    required this.onCenterChanged,
  });

  final int? cityId;
  final int? centerId;
  final ValueChanged<int?> onCityChanged;
  final ValueChanged<int?> onCenterChanged;

  static List<Centers> centersOf(List<Cities> cities, int? cityId) {
    if (cityId == null) return const [];
    for (final city in cities) {
      if (city.id == cityId) return city.centers ?? const [];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChooseLocationCubit, ChooseLocationStates>(
      builder: (context, state) {
        final locationCubit = ChooseLocationCubit.get(context);
        final cities = locationCubit.allCitiesList;
        if (cities.isEmpty) {
          return switch (state) {
            GetAllCitiesAndCentersLoading() => const FilterFieldLoader(),
            GetAllCitiesAndCentersError(:final message) => FilterLoadError(
              message: message,
              onRetry: locationCubit.getAllCitiesAndCenters,
            ),
            _ => const FilterNoOptions(),
          };
        }
        final selectedCity = cities.any((c) => c.id == cityId) ? cityId : null;
        final centers = centersOf(cities, cityId);
        final selectedCenter = centers.any((c) => c.id == centerId)
            ? centerId
            : null;
        final centerDecoration = filterFieldDecoration(
          context.tr(LocaleKeys.chooseCenter),
          Icons.my_location_outlined,
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: ValueKey('city_$selectedCity'),
                initialValue: selectedCity,
                isExpanded: true,
                items: [
                  for (final city in cities)
                    DropdownMenuItem<int>(
                      value: city.id,
                      child: Text(
                        city.name ?? '',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: onCityChanged,
                decoration: filterFieldDecoration(
                  context.tr(LocaleKeys.chooseGovernment),
                  Icons.location_city_outlined,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: (selectedCity == null || centers.isEmpty)
                  ? DropdownButtonFormField<int>(
                      items: const [],
                      onChanged: null,
                      decoration: centerDecoration,
                    )
                  : DropdownButtonFormField<int>(
                      key: ValueKey('center_${selectedCity}_$selectedCenter'),
                      initialValue: selectedCenter,
                      isExpanded: true,
                      items: [
                        for (final center in centers)
                          DropdownMenuItem<int>(
                            value: center.id,
                            child: Text(
                              center.name ?? '',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: onCenterChanged,
                      decoration: centerDecoration,
                    ),
            ),
          ],
        );
      },
    );
  }
}
