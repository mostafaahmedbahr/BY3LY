import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'filter_option_chip.dart';
import 'filter_section_card.dart';

/// One option of a [FilterChoiceSection].
typedef FilterChoice<T> = ({T value, String label, IconData? icon});

/// Single-select chips section: an "All" chip (null = no filter) followed
/// by [choices].
class FilterChoiceSection<T> extends StatelessWidget {
  const FilterChoiceSection({
    super.key,
    required this.icon,
    required this.title,
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.allIcon,
  });

  final IconData icon;
  final String title;
  final List<FilterChoice<T>> choices;
  final T? selected;
  final ValueChanged<T?> onSelected;

  /// Icon of the "All" chip; null when the other chips have none either.
  final IconData? allIcon;

  @override
  Widget build(BuildContext context) {
    return FilterSectionCard(
      icon: icon,
      title: title,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilterOptionChip(
            icon: allIcon,
            label: context.tr(LocaleKeys.all),
            selected: selected == null,
            onSelected: () => onSelected(null),
          ),
          for (final choice in choices)
            FilterOptionChip(
              icon: choice.icon,
              label: choice.label,
              selected: selected == choice.value,
              onSelected: () => onSelected(choice.value),
            ),
        ],
      ),
    );
  }
}
