import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_states.dart';
import 'package:by3ly/features/packages/presentation/view_model/packages_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/ad_form_step.dart';
import '../../view_model/add_new_ad_cubit.dart';
import '../../view_model/add_new_ad_states.dart';
import 'ad_form_bottom_bar.dart';
import 'ad_form_labels.dart';
import 'ad_payment_sheet.dart';
import 'premium_hero_header.dart';
import 'premium_step_indicator.dart';
import 'steps/ad_form_step_view.dart';

/// Body of the add / edit ad screen: a hero with the completion
/// percentage, the step indicator, the current step's card and a pinned
/// bottom bar.
class AddNewAdViewBody extends StatefulWidget {
  const AddNewAdViewBody({super.key, this.adToEdit, this.initialStep});

  final Ads? adToEdit;
  final AdFormStep? initialStep;

  @override
  State<AddNewAdViewBody> createState() => _AddNewAdViewBodyState();
}

class _AddNewAdViewBodyState extends State<AddNewAdViewBody> {
  late AdFormStep _step = widget.initialStep ?? AdFormStep.values.first;

  /// 1 forward, -1 back: the direction of the step transition.
  int _stepDirection = 1;

  /// True while refreshing the profile to know whether the package still
  /// covers a free publish.
  bool _checkingPackage = false;

  /// True while the payment sheet is on screen, so it never opens twice
  /// and shows the errors itself.
  bool _paymentSheetOpen = false;

  /// The ad was published from inside the payment sheet: the page pops
  /// once the sheet has closed.
  bool _publishedFromSheet = false;

  AddNewAdCubit get _cubit => context.read<AddNewAdCubit>();

  bool _paymentsEnabled() => context.read<ProfileCubit>().paymentsEnabled;

  @override
  void initState() {
    super.initState();
    // Governorates load at app start; refetch only if that failed (no
    // internet then, for instance) so the dropdowns never stay empty.
    final locationCubit = context.read<ChooseLocationCubit>();
    if (locationCubit.cities.isEmpty && locationCubit.state is! CitiesLoading) {
      locationCubit.loadCities();
    }

    final user = context.read<ProfileCubit>().user;
    final profileCityId = asIntOrNull(user?.cityId);
    final profileCenterId = asIntOrNull(user?.centerId);
    final ad = widget.adToEdit;
    if (ad == null) {
      _cubit.initLocation(
        defaultCityId: profileCityId,
        defaultCenterId: profileCenterId,
      );
      return;
    }
    _cubit.fillFromAd(
      ad,
      profileCityId: profileCityId,
      profileCenterId: profileCenterId,
    );
    final categoryId = ad.categoryId;
    if (categoryId != null) {
      context.read<AllSubCategoriesCubit>().getAllSubCategories(
        categoryId: categoryId,
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _goTo(AdFormStep step) {
    setState(() {
      _stepDirection = step.index > _step.index ? 1 : -1;
      _step = step;
    });
  }

  void _onNext() {
    if (_step.isLast) {
      _onSubmit();
      return;
    }
    final error = _cubit.validateStep(_step);
    if (error != null) {
      _showMessage(error.message(context));
      return;
    }
    _goTo(_step.next);
  }

  /// Edit, publish for free, or ask for payment.
  Future<void> _onSubmit() async {
    final cubit = _cubit;
    final error = cubit.validate();
    if (error != null) {
      _showMessage(error.message(context));
      return;
    }
    if (cubit.isEditMode) {
      cubit.submitEdit();
      return;
    }
    // With payments switched off there is no payment step at all.
    if (!_paymentsEnabled()) {
      cubit.submit();
      return;
    }

    // `ads_limit` drops after every ad, so refresh the profile first. On
    // failure the last loaded profile decides.
    final profileCubit = context.read<ProfileCubit>();
    setState(() => _checkingPackage = true);
    try {
      await profileCubit.getProfile();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _checkingPackage = false);

    if (profileCubit.user?.canPublishFree ?? false) {
      cubit.submit();
    } else {
      _openPaymentSheet();
    }
  }

  Future<void> _openPaymentSheet() async {
    if (!_paymentsEnabled() || _paymentSheetOpen) return;
    _paymentSheetOpen = true;
    _publishedFromSheet = false;
    await showAdPaymentSheet(context);
    _paymentSheetOpen = false;
    if (!mounted || !_publishedFromSheet) return;
    _publishedFromSheet = false;
    Navigator.pop(context, true);
  }

  void _onStateChanged(BuildContext context, AddNewAdStates state) {
    switch (state) {
      case AddNewAdSuccessState(:final message):
        // The profile (wallet + ads_limit) refreshes itself through
        // AdsChanges; the package counter is refetched here.
        if (!_cubit.isEditMode) context.read<PackagesCubit>().getPackages();
        Toast.showSuccessToast(
          context: context,
          msg: (message?.trim().isNotEmpty ?? false)
              ? message!
              : context.tr(LocaleKeys.publishAd),
        );
        if (_paymentSheetOpen) {
          // The sheet closes itself; the page pops after it (see
          // _openPaymentSheet).
          _publishedFromSheet = true;
        } else {
          Navigator.pop(context, true);
        }
      case AddNewAdPaymentRequiredState(:final message):
        // With payments off there is no payment step to open.
        if (!_paymentSheetOpen && _paymentsEnabled()) {
          _showMessage(message);
          _openPaymentSheet();
        }
      case AddNewAdErrorState(:final message):
        // The open sheet shows the error itself.
        if (!_paymentSheetOpen) _showMessage(message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddNewAdCubit, AddNewAdStates>(
      listener: _onStateChanged,
      builder: (context, state) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                context.colors.surfaceVariant.withValues(alpha: 0.55),
                context.colors.background,
              ],
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: PremiumHeroHeader(currentStep: _step),
                ),
                PremiumStepIndicator(currentStep: _step),
                Expanded(child: _stepContent()),
                AdFormBottomBar(
                  showBack: !_step.isFirst,
                  isLastStep: _step.isLast,
                  isEditMode: _cubit.isEditMode,
                  busy: state is AddNewAdSubmittingState || _checkingPackage,
                  onBack: () => _goTo(_step.previous),
                  onNext: _onNext,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stepContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      transitionBuilder: (child, animation) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        );
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 0.04 * _stepDirection),
              end: Offset.zero,
            ).animate(fade),
            child: child,
          ),
        );
      },
      child: SingleChildScrollView(
        key: ValueKey(_step),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: AdFormStepView(step: _step),
      ),
    );
  }
}
