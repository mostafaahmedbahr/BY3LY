import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/ad_form_step.dart';

extension AdFormStepLabels on AdFormStep {
  IconData get icon => switch (this) {
    AdFormStep.category => Icons.category_rounded,
    AdFormStep.details => Icons.article_rounded,
    AdFormStep.price => Icons.payments_rounded,
    AdFormStep.images => Icons.photo_library_rounded,
    AdFormStep.shipping => Icons.local_shipping_rounded,
    AdFormStep.location => Icons.location_on_rounded,
  };

  String title(BuildContext context) => context.tr(switch (this) {
    AdFormStep.category => LocaleKeys.category,
    AdFormStep.details => LocaleKeys.adName,
    AdFormStep.price => LocaleKeys.priceAndOffer,
    AdFormStep.images => LocaleKeys.selectImages,
    AdFormStep.shipping => LocaleKeys.shippingType,
    AdFormStep.location => LocaleKeys.place,
  });
}

extension AdFormErrorMessage on AdFormError {
  String message(BuildContext context) => context.tr(switch (this) {
    AdFormError.categoryRequired => LocaleKeys.categoryRequired,
    AdFormError.subCategoryRequired => LocaleKeys.subCategoryRequired,
    AdFormError.nameRequired => LocaleKeys.nameRequired,
    AdFormError.descRequired => LocaleKeys.descRequired,
    AdFormError.priceRequired => LocaleKeys.priceRequired,
    AdFormError.imagesRequired => LocaleKeys.imagesRequired,
    AdFormError.cityRequired => LocaleKeys.cityRequired,
    AdFormError.centerRequired => LocaleKeys.centerRequired,
  });
}
