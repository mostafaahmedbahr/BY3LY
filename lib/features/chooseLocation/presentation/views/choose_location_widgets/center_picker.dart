import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/cities_centers_model.dart';
import '../../view_model/choose_location_cubit.dart';
import '../../view_model/choose_location_states.dart';
import 'location_picker_section.dart';

/// Center picker for the chosen governorate; hidden until one is chosen.
class CenterPicker extends StatelessWidget {
  const CenterPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChooseLocationCubit, ChooseLocationStates>(
      builder: (context, state) {
        final cubit = context.read<ChooseLocationCubit>();
        if (cubit.selectedCity == null) return const SizedBox.shrink();
        return LocationPickerSection<CenterModel>(
          title: context.tr(LocaleKeys.center),
          options: cubit.centers,
          labelOf: (center) => center.name,
          selected: cubit.selectedCenter,
          onSelected: cubit.selectCenter,
          onChange: cubit.clearCenter,
        );
      },
    );
  }
}
