import 'package:by3ly/features/allSubCategories/presentation/views/all_sub_categories_args.dart';
import 'package:by3ly/features/allSubCategories/presentation/views/all_sub_categories_view.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/views/choose_location_view.dart';
import 'package:by3ly/features/layout/presentation/views/layout_view.dart';
import 'package:by3ly/features/login/presentation/view_model/login_cubit.dart';
import 'package:by3ly/features/login/presentation/views/login_view.dart';
import 'package:by3ly/features/register/presentation/views/register_view.dart';
import 'package:by3ly/features/splash/presentation/views/splash_view.dart';
import '../../features/allCategories/presentation/view_model/all_categories_cubit.dart';
import '../../features/allCategories/presentation/views/all_categories_view.dart';
import '../../features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import '../../features/allSubCategoriesProducts/presentation/view_model/all_sub_categories_products_cubit.dart';
import '../../features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_args.dart';
import '../../features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_view.dart';
import '../../features/changePassword/presentation/view_model/change_password_cubit.dart';
import '../../features/changePassword/presentation/views/change_password_view.dart';
import '../../features/chat/data/models/chat_models.dart';
import '../../features/chat/presentation/view_model/chat_cubit.dart';
import '../../features/chat/presentation/view_model/chat_unread_cubit.dart';
import '../../features/chat/presentation/view_model/conversations_cubit.dart';
import '../../features/chat/presentation/views/chat_view.dart';
import '../../features/chat/presentation/views/conversations_view.dart';
import '../../features/notifications/presentation/views/notifications_view.dart';
import '../../features/legalContent/data/models/legal_content_model.dart';
import '../../features/legalContent/presentation/views/legal_content_view.dart';
import '../../features/chooseLocation/data/repos/choose_location_repos.dart';
import '../../features/otp/presentation/view_model/otp_cubit.dart';
import '../../features/otp/presentation/views/otp_view.dart';
import '../../features/compare/presentation/views/compare_view.dart';
import '../../features/packages/presentation/view_model/packages_cubit.dart';
import '../../features/packages/presentation/views/packages_view.dart';
import '../../features/productDetails/presentation/view_model/product_details_cubit.dart';
import '../../features/productDetails/presentation/views/product_details_view.dart';
import '../../features/register/presentation/view_model/register_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/register/data/repos/register_repo.dart';
import 'package:by3ly/features/login/data/repos/login_repo.dart';
import 'package:by3ly/features/otp/data/repos/otp_repo.dart';
import 'package:by3ly/features/productDetails/data/repos/product_details_repo.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo.dart';
import 'package:by3ly/features/allSubCategoriesProducts/data/repos/all_sub_categories_products_repos.dart';
import 'package:by3ly/features/changePassword/data/repos/change_password_repo.dart';
import 'package:by3ly/features/packages/data/repos/packages_repo.dart';
import 'package:by3ly/features/chat/data/repos/chat_repository.dart';

class AppRouter {
  final navigatorKey = GlobalKey<NavigatorState>();
  Route? generateRoute(RouteSettings settings) {
    //this arguments to be passed in any screen like this ( arguments as ClassName )
    final arguments = settings.arguments;

    switch (settings.name) {
      case Routes.splashView:
        return MaterialPageRoute(builder: (context) => const SplashView());
      case Routes.loginView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => LoginCubit(getIt.get<LoginRepo>()),
            child: const LoginView(),
          ),
        );
      case Routes.layoutView:
        return MaterialPageRoute(builder: (context) => const LayoutView());
      case Routes.otpView:
        final String email = (arguments as String?) ?? '';
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => OtpCubit(getIt.get<OtpRepo>(), email: email),
            child: const OtpView(),
          ),
        );
      case Routes.chooseLocationView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                ChooseLocationCubit(getIt.get<ChooseLocationRepos>())
                  ..loadCities(),
            child: const ChooseLocationView(),
          ),
        );
      case Routes.registerView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => RegisterCubit(getIt.get<RegisterRepo>()),
            child: const RegisterView(),
          ),
        );
      case Routes.changePasswordView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                ChangePasswordCubit(getIt.get<ChangePasswordRepo>()),
            child: const ChangePasswordView(),
          ),
        );
      case Routes.allSubCategoriesView:
        final args = arguments as AllSubCategoriesArgs;
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) {
              final cubit = AllSubCategoriesCubit(
                getIt.get<AllSubCategoriesRepo>(),
              );
              // A locked category shows a placeholder: nothing to load.
              if (args.mainCategoryIsAvailable) {
                cubit.getAllSubCategories(categoryId: args.mainCategoryId);
              }
              return cubit;
            },
            child: AllSubCategoriesView(
              mainCategoryName: args.mainCategoryName,
              mainCategoryId: args.mainCategoryId,
              mainCategoryImage: args.mainCategoryImage,
              mainCategoryIsAvailable: args.mainCategoryIsAvailable,
            ),
          ),
        );
      case Routes.allSubCategoriesProductsView:
        final args = arguments as AllSubCategoriesProductsArgs;
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => AllSubCategoriesProductsCubit(
              getIt.get<AllSubCategoriesProductsRepos>(),
              subCategoryId: args.subCategoryId,
            )..fetch(),
            child: AllSubCategoriesProductsView(
              subCategoryName: args.subCategoryName,
            ),
          ),
        );
      case Routes.productDetailsView:
        final args = arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                ProductDetailsCubit(getIt.get<ProductDetailsRepo>())
                  ..getProductDetailsData(
                    productId: args["productId"],
                    type: args["type"],
                  ),
            child: ProductDetailsView(
              productId: args["productId"],
              type: args["type"],
            ),
          ),
        );
      case Routes.allCategoriesView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                AllCategoriesCubit(getIt.get<AllCategoriesRepo>())
                  ..getAllCategories(),
            child: const AllCategoriesView(),
          ),
        );
      case Routes.compareView:
        return MaterialPageRoute(builder: (context) => const CompareView());
      case Routes.packagesView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                PackagesCubit(getIt.get<PackagesRepo>())..getPackages(),
            child: const PackagesView(),
          ),
        );
      case Routes.conversationsView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ConversationsCubit(
              getIt.get<ChatRepository>(),
              getIt.get<ChatUnreadCubit>(),
            ),
            child: const ConversationsView(),
          ),
        );
      case Routes.chatView:
        final conversation = arguments as ConversationModel;
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ChatCubit(
              getIt.get<ChatRepository>(),
              getIt.get<ChatUnreadCubit>(),
              conversation: conversation,
            ),
            child: const ChatView(),
          ),
        );
      case Routes.notificationsView:
        // NotificationsCubit is provided at the app root, nothing extra needed.
        return MaterialPageRoute(
          builder: (context) => const NotificationsView(),
        );
      case Routes.aboutView:
        return MaterialPageRoute(
          builder: (context) =>
              const LegalContentView(type: LegalContentType.about),
        );
      case Routes.termsView:
        return MaterialPageRoute(
          builder: (context) =>
              const LegalContentView(type: LegalContentType.terms),
        );
      case Routes.privacyPolicyView:
        return MaterialPageRoute(
          builder: (context) =>
              const LegalContentView(type: LegalContentType.privacy),
        );

      default:
        return null;
    }
  }
}
