import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/ad_form_step.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/republish_ad_cubit.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/ad_payment_sheet.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/republish_advice_model.dart';
import '../../../data/repos/advertisements_repos.dart';
import 'ad_palette.dart';
import 'republish_advice_sheet.dart';

/// Bringing an ad back: advice first, then edit, resume or republish.
abstract final class AdRepublishFlow {
  /// Shows the advice (or a plain confirmation when there is none), then
  /// runs what the user picked: [onEdit] opened at a form step, [onResume]
  /// for a paused ad, or the republish itself.
  ///
  /// Returns true when the ad was edited or republished. The outcome of
  /// [onResume] is reported by the caller's own cubit.
  static Future<bool> start(
    BuildContext context, {
    required int adId,
    required bool isExpired,
    required Future<bool> Function(AdFormStep step) onEdit,
    required VoidCallback onResume,
  }) async {
    final advice = await _withLoading(context, _loadAdvice(adId));
    if (!context.mounted) return false;

    final endPoint = advice?.continueEndpoint;
    final republish = endPoint == null
        ? isExpired
        : endPoint == EndPoints.republishAd;

    if (advice != null && advice.shouldShow) {
      final choice = await showRepublishAdviceSheet(
        context,
        advice: advice,
        republish: republish,
      );
      if (choice == null || !context.mounted) return false;
      if (choice.editStep case final step?) return onEdit(step);
    } else if (!await _confirm(context, republish: republish)) {
      return false;
    }
    if (!context.mounted) return false;

    if (republish) return _republish(context, adId);
    onResume();
    return false;
  }

  /// Null on failure: the advice is optional and must never block the ad.
  static Future<RepublishAdvice?> _loadAdvice(int adId) async {
    final result = await getIt.get<AdvertisementsRepo>().getRepublishAdvice(
      adId: adId,
    );
    return result.fold(
      (_) => null,
      (model) => model.status == true ? model.data : null,
    );
  }

  static Future<bool> _confirm(
    BuildContext context, {
    required bool republish,
  }) {
    final title = context.tr(
      republish ? LocaleKeys.republishAd : LocaleKeys.resumeAd,
    );
    return AppConfirmDialog.show(
      context,
      title: title,
      message: context.tr(
        republish ? LocaleKeys.republishAdConfirm : LocaleKeys.resumeAdConfirm,
      ),
      confirmText: title,
      icon: AdPalette.toggleIcon(false),
      accentColor: AdPalette.resume,
    );
  }

  /// Same rules as publishing a new ad: free while payments are off or the
  /// package covers it, otherwise through the payment sheet.
  static Future<bool> _republish(BuildContext context, int adId) async {
    final profileCubit = context.read<ProfileCubit>();
    final cubit = RepublishAdCubit(
      getIt.get<AddAdvertisementsRepos>(),
      adId: adId,
    );
    try {
      var payFirst = false;
      if (profileCubit.paymentsEnabled) {
        // `ads_limit` drops after every ad, so refresh the profile first.
        await _withLoading(context, profileCubit.refreshProfileSilently());
        if (!context.mounted) return false;
        payFirst = !(profileCubit.user?.canPublishFree ?? false);
      }
      if (!payFirst) {
        await _withLoading(context, cubit.submit());
        if (!context.mounted) return false;
        payFirst =
            cubit.state is AddNewAdPaymentRequiredState &&
            profileCubit.paymentsEnabled;
      }

      // The payment sheet shows its own errors.
      var showError = !payFirst;
      if (payFirst) {
        await showAdPaymentSheet(context, cubit: cubit);
        if (!context.mounted) return false;
        // Dismissed while the request was still running: wait for it.
        if (cubit.isSubmitting) {
          showError = true;
          await _withLoading(
            context,
            cubit.stream.firstWhere((s) => s is! AddNewAdSubmittingState),
          );
          if (!context.mounted) return false;
        }
      }

      switch (cubit.state) {
        case AddNewAdSuccessState(:final message):
          Toast.showSuccessToast(
            context: context,
            msg: (message?.trim().isNotEmpty ?? false)
                ? message!
                : context.tr(LocaleKeys.republishAd),
          );
          return true;
        case AddNewAdErrorState(:final message) ||
                AddNewAdPaymentRequiredState(:final message)
            when showError:
          Toast.showErrorToast(context: context, msg: message);
          return false;
        default:
          return false;
      }
    } finally {
      await cubit.close();
    }
  }

  /// Blocks the screen with a spinner while [future] runs.
  static Future<T> _withLoading<T>(
    BuildContext context,
    Future<T> future,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(canPop: false, child: CustomLoading()),
    );
    navigator.push(route);
    try {
      return await future;
    } finally {
      // Already gone when a revoked session replaced the whole stack.
      if (route.isActive) navigator.removeRoute(route);
    }
  }
}
