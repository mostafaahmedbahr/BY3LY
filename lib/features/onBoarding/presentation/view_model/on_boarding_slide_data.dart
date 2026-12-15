import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';

/// Static content of one onboarding slide. [titleKey] and [bodyKey] are
/// locale keys, translated at build time so a language switch is picked up.
class OnBoardingSlideData {
  const OnBoardingSlideData({
    required this.image,
    required this.titleKey,
    required this.bodyKey,
  });

  final String image;
  final String titleKey;
  final String bodyKey;

  static const List<OnBoardingSlideData> all = [
    OnBoardingSlideData(
      image: AppImages.onBoarding1,
      titleKey: LocaleKeys.youWillSellAndFindEverything,
      bodyKey: LocaleKeys.enjoySafeAndReliableShoppingExperience,
    ),
    OnBoardingSlideData(
      image: AppImages.onBoarding2,
      titleKey: LocaleKeys.easyAndFastPurchaseProcess,
      bodyKey: LocaleKeys.compareProductsBeforeBuying,
    ),
    OnBoardingSlideData(
      image: AppImages.onBoarding3,
      titleKey: LocaleKeys.startYourBusinessNow,
      bodyKey: LocaleKeys.easiestWayToStartOnlineBusiness,
    ),
  ];
}
