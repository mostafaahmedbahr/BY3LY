import 'package:flutter/material.dart';

import '../../../view_model/ad_form_step.dart';
import '../ad_form_labels.dart';
import '../form_card.dart';
import 'category_step.dart';
import 'details_step.dart';
import 'images_step.dart';
import 'location_step.dart';
import 'price_step.dart';
import 'shipping_step.dart';

/// The card of one wizard step.
class AdFormStepView extends StatelessWidget {
  const AdFormStepView({super.key, required this.step});

  final AdFormStep step;

  @override
  Widget build(BuildContext context) {
    return FormCard(
      step: '${step.index + 1}',
      title: step.title(context),
      child: switch (step) {
        AdFormStep.category => const CategoryStep(),
        AdFormStep.details => const DetailsStep(),
        AdFormStep.price => const PriceStep(),
        AdFormStep.images => const ImagesStep(),
        AdFormStep.shipping => const ShippingStep(),
        AdFormStep.location => const LocationStep(),
      },
    );
  }
}
