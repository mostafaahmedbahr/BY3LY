import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:flutter/material.dart';

import '../view_model/ad_form_step.dart';
import 'ad_form_page.dart';

/// Edits [ad]. Pops with `true` once the changes are saved.
class EditAdView extends StatelessWidget {
  const EditAdView({super.key, required this.ad, this.initialStep});

  final Ads ad;

  /// Opens the form at this step instead of the first one.
  final AdFormStep? initialStep;

  @override
  Widget build(BuildContext context) =>
      AdFormPage(adToEdit: ad, initialStep: initialStep);
}
