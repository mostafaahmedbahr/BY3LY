import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/core/security/certificate_pinning.dart';
import 'package:by3ly/core/security/pin_rotation_manager.dart';
import 'package:by3ly/features/PaymentBalance/data/repos/wallet_repos_imple.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos_imple.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos_imple.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo_imple.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repos_imple.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/repos/all_sub_categories_products_repos_imple.dart';
import 'package:by3ly/features/changePassword/data/repos/change_password_repo_imple.dart';
import 'package:by3ly/features/chat/data/repos/chat_repository_impl.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:by3ly/features/chooseLocation/data/repos/choose_location_repos_imple.dart';
import 'package:by3ly/features/compare/data/repos/compare_repos_imple.dart';
import 'package:by3ly/features/deleteAccount/data/repos/delete_account_repos_imple.dart';
import 'package:by3ly/features/fav/data/repos/fav_repos_imple.dart';
import 'package:by3ly/features/helpSupportChat/data/repos/support_chat_repository_impl.dart';
import 'package:by3ly/features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/features/home/data/repos/home_repo_imple.dart';
import 'package:by3ly/features/howToMakePurchase/data/repos/how_to_make_purchase_repos_imple.dart';
import 'package:by3ly/features/legalContent/data/repos/legal_content_repos_imple.dart';
import 'package:by3ly/features/login/data/repos/login_repos_imple.dart';
import 'package:by3ly/features/notifications/data/repos/notifications_repos_imple.dart';
import 'package:by3ly/features/otp/data/repos/otp_repos_imple.dart';
import 'package:by3ly/features/packages/data/repos/packages_repos_imple.dart';
import 'package:by3ly/features/privacy/data/repos/privacy_repo_imple.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo_imple.dart';
import 'package:by3ly/features/productSeller/data/repos/product_seller_repos_imple.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos_imple.dart';
import 'package:by3ly/features/register/data/repos/register_repo_imple.dart';
import 'package:by3ly/features/reportProduct/data/report_product_repos/report_product_repos_imple.dart';
import 'package:by3ly/features/search/data/repos/search_repos_imple.dart';
import 'package:by3ly/features/seeAllBestView/data/repos/sell_all_best_view_repo_imple.dart';
import 'package:by3ly/features/statistics/data/repos/statistics_repos_imple.dart';
import 'package:by3ly/features/updateProfile/data/repos/update_profile_data_repo_imple.dart';

/// App-wide dependency container.
final getIt = GetIt.instance;

/// Registers every singleton. Call once, after [CacheHelper.init].
Future<void> setup() async {
  // Single router instance shared by MaterialApp and services that need to
  // navigate globally (e.g. forced logout on 401).
  getIt.registerSingleton<AppRouter>(AppRouter());

  // TLS pinning (F-04): restore any cached (rotated) anchors before Dio
  // creates its HttpClient. Bundled anchors are always available as fallback.
  final pinManager = PinRotationManager(store: const CacheHelperPinStore());
  await pinManager.load();
  getIt.registerSingleton<PinRotationManager>(pinManager);

  final dio = Dio();
  configureCertificatePinning(dio, () => getIt<PinRotationManager>().anchors);
  pinManager.onAnchorsChanged = (anchors) =>
      reconfigureCertificatePinning(dio, anchors);
  getIt.registerSingleton<ApiService>(ApiService(dio));
  getIt.registerSingleton<AllCategoriesRepoImpl>(
    AllCategoriesRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<RegisterRepoImpl>(
    RegisterRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<HomeRepoImpl>(HomeRepoImpl(getIt.get<ApiService>()));

  getIt.registerSingleton<SellAllBestViewRepoImpl>(
    SellAllBestViewRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<LoginRepoImpl>(
    LoginRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ProfileRepoImpl>(
    ProfileRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<OtpReposImpl>(OtpReposImpl(getIt.get<ApiService>()));

  getIt.registerSingleton<ChooseLocationReposImpl>(
    ChooseLocationReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<FavDataRepoImpl>(
    FavDataRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<SearchReposImpl>(
    SearchReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<DeleteAccountReposImple>(
    DeleteAccountReposImple(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ProductDetailsRepoImpl>(
    ProductDetailsRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<AddAdvertisementsRepoImpl>(
    AddAdvertisementsRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<AdvertisementsRepoImpl>(
    AdvertisementsRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<AllSubCategoriesRepoImpl>(
    AllSubCategoriesRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<AllSubCategoriesProductsReposImpl>(
    AllSubCategoriesProductsReposImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ProductSellerRepoImpl>(
    ProductSellerRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<HowToMakePurchaseRepoImpl>(
    HowToMakePurchaseRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<LegalContentRepoImpl>(
    LegalContentRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<NotificationsDataRepoImpl>(
    NotificationsDataRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ReportProductsReposImpl>(
    ReportProductsReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<UpdateProfileDataRepoImpl>(
    UpdateProfileDataRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<ChangePasswordRepoImpl>(
    ChangePasswordRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<CompareReposImpl>(
    CompareReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<PackagesRepoImpl>(
    PackagesRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<WalletRepoImpl>(
    WalletRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<StatisticsRepoImpl>(
    StatisticsRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<PrivacyRepoImpl>(
    PrivacyRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ChatRepositoryImpl>(
    ChatRepositoryImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<ChatUnreadCubit>(
    ChatUnreadCubit(getIt.get<ChatRepositoryImpl>()),
  );

  getIt.registerSingleton<SupportChatRepositoryImpl>(
    SupportChatRepositoryImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<SupportUnreadCubit>(
    SupportUnreadCubit(getIt.get<SupportChatRepositoryImpl>()),
  );
}
