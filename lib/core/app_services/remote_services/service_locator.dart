import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/core/security/certificate_pinning.dart';
import 'package:by3ly/core/security/pin_rotation_manager.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos_imple.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos_imple.dart';
import 'package:by3ly/features/advertisements/data/repos/advertisements_repos.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo_imple.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo_imple.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/repos/all_sub_categories_products_repos_imple.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/repos/all_sub_categories_products_repos.dart';
import 'package:by3ly/features/changePassword/data/repos/change_password_repo_imple.dart';
import 'package:by3ly/features/changePassword/data/repos/change_password_repo.dart';
import 'package:by3ly/features/chat/data/repos/chat_repository_impl.dart';
import 'package:by3ly/features/chat/data/repos/chat_repository.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:by3ly/features/chooseLocation/data/repos/choose_location_repos_imple.dart';
import 'package:by3ly/features/chooseLocation/data/repos/choose_location_repos.dart';
import 'package:by3ly/features/compare/data/repos/compare_repos_imple.dart';
import 'package:by3ly/features/compare/data/repos/compare_repos.dart';
import 'package:by3ly/features/deleteAccount/data/repos/delete_account_repos_imple.dart';
import 'package:by3ly/features/deleteAccount/data/repos/delete_account_repos.dart';
import 'package:by3ly/features/fav/data/repos/fav_repos_imple.dart';
import 'package:by3ly/features/fav/data/repos/fav_repos.dart';
import 'package:by3ly/features/helpSupportChat/data/repos/support_chat_repository_impl.dart';
import 'package:by3ly/features/helpSupportChat/data/repos/support_chat_repository.dart';
import 'package:by3ly/features/helpSupportChat/presentation/view_model/support_unread_cubit.dart';
import 'package:by3ly/features/home/data/repos/home_repo_impl.dart';
import 'package:by3ly/features/home/data/repos/home_repo.dart';
import 'package:by3ly/features/howToMakePurchase/data/repos/how_to_make_purchase_repo_impl.dart';
import 'package:by3ly/features/howToMakePurchase/data/repos/how_to_make_purchase_repo.dart';
import 'package:by3ly/features/legalContent/data/repos/legal_content_repo_impl.dart';
import 'package:by3ly/features/legalContent/data/repos/legal_content_repo.dart';
import 'package:by3ly/features/login/data/repos/login_repo_impl.dart';
import 'package:by3ly/features/login/data/repos/login_repo.dart';
import 'package:by3ly/features/notifications/data/repos/notifications_repo_impl.dart';
import 'package:by3ly/features/notifications/data/repos/notifications_repo.dart';
import 'package:by3ly/features/otp/data/repos/otp_repo_impl.dart';
import 'package:by3ly/features/otp/data/repos/otp_repo.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo_impl.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo.dart';
import 'package:by3ly/features/PaymentBalance/data/repos/wallet_repo_impl.dart';
import 'package:by3ly/features/PaymentBalance/data/repos/wallet_repo.dart';
import 'package:by3ly/features/privacy/data/repos/privacy_repo_impl.dart';
import 'package:by3ly/features/privacy/data/repos/privacy_repo.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo_impl.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo.dart';
import 'package:by3ly/features/productSeller/data/repos/product_seller_repo_impl.dart';
import 'package:by3ly/features/productSeller/data/repos/product_seller_repo.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos_imple.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos.dart';
import 'package:by3ly/features/register/data/repos/register_repo_imple.dart';
import 'package:by3ly/features/register/data/repos/register_repo.dart';
import 'package:by3ly/features/reportProduct/data/report_product_repos/report_product_repos_imple.dart';
import 'package:by3ly/features/reportProduct/data/report_product_repos/report_product_repos.dart';
import 'package:by3ly/features/search/data/repos/search_repos_imple.dart';
import 'package:by3ly/features/search/data/repos/search_repos.dart';
import 'package:by3ly/features/seeAllBestView/data/repos/see_all_best_view_repo_impl.dart';
import 'package:by3ly/features/seeAllBestView/data/repos/see_all_best_view_repo.dart';
import 'package:by3ly/features/updateProfile/data/repos/update_profile_data_repo_imple.dart';
import 'package:by3ly/features/updateProfile/data/repos/update_profile_data_repo.dart';
import 'package:by3ly/features/wanted/data/repos/wanted_repo.dart';
import 'package:by3ly/features/wanted/data/repos/wanted_repo_impl.dart';
import 'package:by3ly/features/chatbot/data/repos/chatbot_repo.dart';
import 'package:by3ly/features/chatbot/data/repos/chatbot_repo_impl.dart';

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
  getIt.registerSingleton<AllCategoriesRepo>(
    AllCategoriesRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<RegisterRepo>(
    RegisterRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<HomeRepo>(HomeRepoImpl(getIt.get<ApiService>()));

  getIt.registerSingleton<SeeAllBestViewRepo>(
    SeeAllBestViewRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<LoginRepo>(LoginRepoImpl(getIt.get<ApiService>()));

  getIt.registerSingleton<ProfileRepos>(
    ProfileRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<OtpRepo>(OtpRepoImpl(getIt.get<ApiService>()));

  getIt.registerSingleton<ChooseLocationRepos>(
    ChooseLocationReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<FavRepos>(FavDataRepoImpl(getIt.get<ApiService>()));
  getIt.registerSingleton<SearchRepos>(
    SearchReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<DeleteAccountRepos>(
    DeleteAccountReposImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ProductDetailsRepo>(
    ProductDetailsRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<AddAdvertisementsRepos>(
    AddAdvertisementsRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<AdvertisementsRepo>(
    AdvertisementsRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<AllSubCategoriesRepo>(
    AllSubCategoriesRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<AllSubCategoriesProductsRepos>(
    AllSubCategoriesProductsReposImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ProductSellerRepo>(
    ProductSellerRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<HowToMakePurchaseRepo>(
    HowToMakePurchaseRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<LegalContentRepo>(
    LegalContentRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<NotificationsRepo>(
    NotificationsRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ReportProductsRepos>(
    ReportProductsReposImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<UpdateProfileDataRepos>(
    UpdateProfileDataRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<ChangePasswordRepo>(
    ChangePasswordRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<CompareRepos>(
    CompareReposImpl(getIt.get<ApiService>(), getIt.get<ProductDetailsRepo>()),
  );
  getIt.registerSingleton<PackagesRepo>(
    PackagesRepoImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<WalletRepo>(WalletRepoImpl(getIt.get<ApiService>()));
  getIt.registerSingleton<PrivacyRepo>(
    PrivacyRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<WantedRepo>(WantedRepoImpl(getIt.get<ApiService>()));
  getIt.registerSingleton<ChatbotRepo>(
    ChatbotRepoImpl(getIt.get<ApiService>()),
  );

  getIt.registerSingleton<ChatRepository>(
    ChatRepositoryImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<ChatUnreadCubit>(
    ChatUnreadCubit(getIt.get<ChatRepository>()),
  );

  getIt.registerSingleton<SupportChatRepository>(
    SupportChatRepositoryImpl(getIt.get<ApiService>()),
  );
  getIt.registerSingleton<SupportUnreadCubit>(
    SupportUnreadCubit(getIt.get<SupportChatRepository>()),
  );
}
