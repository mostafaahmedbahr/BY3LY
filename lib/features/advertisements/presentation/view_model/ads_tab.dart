import 'package:by3ly/lang/locale_keys.dart';

import '../../data/models/my_ads_data_model.dart';

/// Filter tabs on the "my ads" page.
enum AdsTab {
  all(LocaleKeys.all),
  active(LocaleKeys.activeNow),
  inactive(LocaleKeys.inactiveAd);

  const AdsTab(this.labelKey);

  final String labelKey;

  bool includes(Ads ad) => switch (this) {
    AdsTab.all => true,
    AdsTab.active => ad.isActive,
    AdsTab.inactive => !ad.isActive,
  };
}
