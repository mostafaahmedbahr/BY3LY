import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/edit_ad_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../../../data/models/my_ads_data_model.dart';
import '../../view_model/advertisements_cubit.dart';
import '../../view_model/advertisements_states.dart';
import '../ad_details_view.dart';
import 'ad_palette.dart';

/// The seller's actions on one of their ads, shared by the list card, the
/// options sheet and the details page so each flow lives in one place.
///
/// Every method reads [AdvertisementsCubit] from [context], so [context]
/// must sit under the cubit's provider.
abstract final class AdActions {
  /// Opens [EditAdView]. Returns true when the ad was saved.
  static Future<bool> edit(BuildContext context, Ads ad) async {
    final updated = await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: EditAdView(ad: ad),
      ),
    );
    return updated == true;
  }

  /// Opens [AdDetailsView]. Returns true when the ad was changed there.
  static Future<bool> openDetails(BuildContext context, Ads ad) async {
    final changed = await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: AdDetailsView(ad: ad),
      ),
    );
    return changed == true;
  }

  /// Asks for confirmation, then deletes the ad.
  static Future<void> confirmDelete(BuildContext context, Ads ad) async {
    final adId = ad.id;
    if (adId == null) return;
    final title = context.tr(LocaleKeys.deleteAd);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: title,
      message: context.tr(LocaleKeys.deleteAdConfirm),
      confirmText: title,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && context.mounted) {
      await context.read<AdvertisementsCubit>().deleteAd(adId: adId);
    }
  }

  /// Asks for confirmation, then pauses an active ad or resumes a paused
  /// one.
  static Future<void> confirmTogglePause(BuildContext context, Ads ad) async {
    final adId = ad.id;
    if (adId == null) return;
    final pause = ad.isActive;
    final title = context.tr(pause ? LocaleKeys.pauseAd : LocaleKeys.resumeAd);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: title,
      message: context.tr(
        pause ? LocaleKeys.pauseAdConfirm : LocaleKeys.resumeAdConfirm,
      ),
      confirmText: title,
      icon: AdPalette.toggleIcon(pause),
      accentColor: pause ? AppColors.mainColor : AdPalette.resume,
    );
    if (!confirmed || !context.mounted) return;
    final cubit = context.read<AdvertisementsCubit>();
    await (pause ? cubit.pauseAd(adId: adId) : cubit.resumeAd(adId: adId));
  }

  /// Shows the toast / snackbar for a finished delete or pause/resume.
  /// Returns true when [state] was such a result.
  static bool showResult(BuildContext context, AdvertisementsStates state) {
    switch (state) {
      case DeleteAdSuccessState(:final message):
        _showSuccess(context, message, context.tr(LocaleKeys.deleteAd));
      case PauseResumeAdSuccessState(:final message, :final isPaused):
        _showSuccess(
          context,
          message,
          context.tr(isPaused ? LocaleKeys.pauseAd : LocaleKeys.resumeAd),
        );
      case DeleteAdErrorState(:final error):
      case PauseResumeAdErrorState(:final error):
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      default:
        return false;
    }
    return true;
  }

  static void _showSuccess(
    BuildContext context,
    String? message,
    String fallback,
  ) {
    final text = message?.trim() ?? '';
    Toast.showSuccessToast(
      context: context,
      msg: text.isNotEmpty ? message! : fallback,
    );
  }
}
