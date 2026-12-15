import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/settings_model.dart';
import '../../view_model/privacy_cubit.dart';
import 'privacy_method_chip.dart';

/// One chip per contact method the backend offers; tapping selects it.
class PrivacyContactMethods extends StatelessWidget {
  const PrivacyContactMethods({super.key, required this.cubit});

  final PrivacyCubit cubit;

  /// The built-in methods use the app's translations; any other method
  /// uses the backend's label, then its raw value.
  String _labelOf(BuildContext context, String value) {
    return switch (value) {
      'chat' => context.tr(LocaleKeys.by3lyChat),
      'phone' => context.tr(LocaleKeys.phone2),
      'both' => context.tr(LocaleKeys.both),
      _ => cubit.settings?.labelOf(value) ?? value,
    };
  }

  @override
  Widget build(BuildContext context) {
    final selected = cubit.selectedContactMethod;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in cubit.contactMethodValues)
          PrivacyMethodChip(
            label: _labelOf(context, value),
            selected: value == selected,
            onTap: () => cubit.selectContactMethod(value),
          ),
      ],
    );
  }
}
