import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:flutter/material.dart';

import 'location_option_tile.dart';
import 'selected_location_card.dart';

/// A titled picker: the chosen option as a summary card with a "change"
/// action, or the full list of options when nothing is chosen.
class LocationPickerSection<T> extends StatelessWidget {
  const LocationPickerSection({
    super.key,
    required this.title,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    required this.onChange,
  });

  final String title;
  final List<T> options;
  final String Function(T option) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final selected = this.selected;
    return Column(
      children: [
        LocationSectionTitle(title),
        const SizedBox(height: 20),
        if (selected != null)
          SelectedLocationCard(label: labelOf(selected), onChange: onChange)
        else
          for (final option in options)
            LocationOptionTile(
              label: labelOf(option),
              onTap: () => onSelected(option),
            ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class LocationSectionTitle extends StatelessWidget {
  const LocationSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(title, style: AppStyles.textStyle16W500Black(context)),
    );
  }
}
