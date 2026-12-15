import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../data/models/packages_model.dart';

/// An amount without a trailing ".0"; "..." when it is unknown.
String formatAmount(num? value) {
  if (value == null) return '...';
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}

/// Only the date part of a server timestamp ("2026-12-31 ..."); "..." when
/// it is missing.
String formatDay(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return '...';
  return text.length > 10 ? text.substring(0, 10) : text;
}

extension PackageDurationLabel on Package {
  /// "Monthly", "3 months", ... or "N days" off the tabs; empty when the
  /// package has no duration.
  String get durationLabel {
    switch (durationMonths) {
      case 1:
        return LocaleKeys.monthly.tr();
      case 3:
        return LocaleKeys.threeMonths.tr();
      case 6:
        return LocaleKeys.sixMonths.tr();
      case 12:
        return LocaleKeys.yearly.tr();
      default:
        final days = durationDays;
        return days == null ? '' : LocaleKeys.durationDays.tr(args: ['$days']);
    }
  }
}
