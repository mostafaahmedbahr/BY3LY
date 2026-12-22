import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:by3ly/features/advertisements/presentation/views/advertisements_widgets/ad_actions.dart';
import 'package:by3ly/features/advertisements/presentation/views/advertisements_widgets/ad_republish_flow.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../view_model/product_details_cubit.dart';
import '../view_model/product_details_states.dart';
import 'product_details_widgets/product_details_app_bar.dart';
import 'product_details_widgets/product_details_loading.dart';
import 'product_details_widgets/product_details_view_body.dart';

/// The product details page. Expects a [ProductDetailsCubit] that already
/// started loading [productId].
class ProductDetailsView extends StatelessWidget {
  const ProductDetailsView({
    super.key,
    required this.productId,
    required this.type,
  });

  final int productId;
  final String type;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductDetailsCubit, ProductDetailsStates>(
      listener: (context, state) {
        if (state is PauseResumeAdSuccessState) {
          final message = state.message?.trim() ?? '';
          Toast.showSuccessToast(
            msg: message.isNotEmpty
                ? message
                : (state.isPaused ? LocaleKeys.pauseAd : LocaleKeys.resumeAd)
                      .tr(),
            context: context,
          );
        } else if (state is PauseResumeAdErrorState) {
          Toast.showErrorToast(msg: state.error, context: context);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductDetailsCubit>();
        final product = cubit.product;

        if (product == null) {
          if (state is GetProductDetailsDataLoadingState ||
              state is ProductDetailsInitialState) {
            return const ProductDetailsLoading();
          }
          return Scaffold(
            backgroundColor: context.colors.background,
            body: CustomErrorWidget(
              error: state is GetProductDetailsDataErrorState
                  ? state.error
                  : null,
              onTap: cubit.refresh,
            ),
          );
        }

        // Pause / resume is only available for the seller's own ad.
        final currentUserId = _currentUserId(context);
        final isOwner =
            currentUserId != null && product.seller?.id == currentUserId;
        final isPaused = product.isPaused == true;

        return Scaffold(
          backgroundColor: context.colors.background,
          appBar: ProductDetailsAppBar(
            productId: productId,
            title: product.name ?? '',
            isFavourite: product.isFavourite == true,
            isOwner: isOwner,
            isPaused: isPaused,
            isBusy: state is PauseResumeAdLoadingState,
            onShare: () =>
                _shareProduct(context, product.name, product.deeplink),
            onTogglePause: () =>
                _confirmPauseResume(context, isPaused: isPaused),
          ),
          body: ProductDetailsViewBody(
            product: product,
            relatedProducts: cubit.relatedProducts,
            isOwner: isOwner,
          ),
        );
      },
    );
  }

  int? _currentUserId(BuildContext context) {
    try {
      return context.read<ProfileCubit>().user?.id;
    } catch (_) {
      return null;
    }
  }

  Future<void> _shareProduct(
    BuildContext context,
    String? name,
    String? link,
  ) async {
    final text = [
      context.tr(LocaleKeys.shareProductText),
      if (name != null && name.isNotEmpty) name,
      if (link != null && link.isNotEmpty) link,
    ].join('\n');
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      if (!context.mounted) return;
      Toast.showErrorToast(
        msg: context.tr(LocaleKeys.shareProductFailed),
        context: context,
      );
    }
  }

  Future<void> _confirmPauseResume(
    BuildContext context, {
    required bool isPaused,
  }) async {
    final cubit = context.read<ProductDetailsCubit>();
    if (isPaused) {
      final ad = Ads.fromJson(cubit.product!.toJson());
      final changed = await AdRepublishFlow.start(
        context,
        adId: productId,
        isExpired: false,
        onEdit: (step) => AdActions.edit(context, ad, initialStep: step),
        onResume: () => cubit.resumeAd(adId: productId),
      );
      if (changed && context.mounted) cubit.refresh();
      return;
    }

    final actionLabel = LocaleKeys.pauseAd.tr();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: actionLabel,
      message: LocaleKeys.pauseAdConfirm.tr(),
      confirmText: actionLabel,
      icon: Icons.pause_rounded,
      accentColor: AppColors.yellowColor,
    );
    if (confirmed && context.mounted) cubit.pauseAd(adId: productId);
  }
}
