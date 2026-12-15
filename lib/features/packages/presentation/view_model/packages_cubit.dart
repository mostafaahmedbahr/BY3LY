import 'package:by3ly/core/extensions/log.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../lang/locale_keys.dart';
import '../../data/models/checkout_request.dart';
import '../../data/models/packages_model.dart';
import '../../data/models/payment_methods_model.dart';
import '../../data/repos/packages_repo.dart';
import 'packages_states.dart';

/// The packages list with its duration tabs, and both checkout flows:
/// wallet, and transfer (payment method + receipt image).
///
/// The transfer half is also used on its own by the add-ad payment sheet
/// and the wallet top-up page.
class PackagesCubit extends Cubit<PackagesStates> {
  PackagesCubit(this.packagesRepo, {ImagePicker? imagePicker})
    : _picker = imagePicker ?? ImagePicker(),
      super(PackagesInitialState());

  static PackagesCubit get(BuildContext context) =>
      BlocProvider.of<PackagesCubit>(context);

  /// The duration tabs, in months. [DurationTabs] labels them by index.
  static const List<int> durationMonths = [1, 3, 6, 12];

  final PackagesRepo packagesRepo;
  final ImagePicker _picker;

  // ----- Packages -----

  PackagesModel? _packagesModel;

  List<Package> get allPackages => _packagesModel?.data?.packages ?? const [];

  /// Whether a subscribed package still has ads left and hasn't ended.
  bool get hasActivePackageWithAds => allPackages.any((p) => p.isActiveWithAds);

  int selectedDurationIndex = 0;

  void changeDuration(int index) {
    if (selectedDurationIndex == index) return;
    if (index < 0 || index >= durationMonths.length) return;
    selectedDurationIndex = index;
    emit(PackagesDurationChangedState());
  }

  /// The packages of the selected duration tab. If no package carries a
  /// duration, every tab shows them all so the screen is never empty just
  /// because of filtering.
  List<Package> get filteredPackages {
    final all = allPackages;
    if (!all.any((p) => p.durationMonths != null)) return all;
    final months = durationMonths[selectedDurationIndex];
    return all.where((p) => p.durationMonths == months).toList();
  }

  Future<void> getPackages() async {
    emit(GetPackagesLoadingState());
    final result = await packagesRepo.getPackages();
    // The caller may have left the screen while the request was in flight
    // (e.g. right after publishing an ad).
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('PackagesCubit getPackages failed: ${failure.errMessage}');
        emit(GetPackagesErrorState(failure.errMessage));
      },
      (model) {
        _packagesModel = model;
        emit(GetPackagesSuccessState());
      },
    );
  }

  // ----- Checkout -----

  int? _subscribingPackageId;

  /// The package being subscribed to right now (only its button spins).
  int? get subscribingPackageId => _subscribingPackageId;
  bool get isSubscribing => _subscribingPackageId != null;

  /// True after a successful checkout on this visit to the packages screen.
  /// The screen returns it as its route result so the caller (My Ads) only
  /// refreshes when something actually changed.
  bool purchasedThisVisit = false;

  Future<void> checkoutWithWallet({required int packageId}) =>
      _checkout(CheckoutRequest.wallet(packageId: packageId));

  /// Does nothing until a payment method and a receipt are chosen.
  Future<void> checkoutWithTransfer({required int packageId}) async {
    final code = selectedMethod?.code;
    final receipt = receiptImage;
    if (code == null || receipt == null) return;
    await _checkout(
      CheckoutRequest(
        packageId: packageId,
        paymentMethod: code,
        receiptPath: receipt.path,
      ),
    );
  }

  Future<void> _checkout(CheckoutRequest request) async {
    if (isSubscribing) return;
    _subscribingPackageId = request.packageId;
    emit(SubscribePackageSubmittingState(request.packageId));

    final result = await packagesRepo.checkout(request);
    _subscribingPackageId = null;
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('PackagesCubit checkout failed: ${failure.errMessage}');
        emit(SubscribePackageErrorState(failure.errMessage));
      },
      (model) {
        // A 2xx response with status:false is a rejection, never a purchase.
        if (model.status == false) {
          final message = model.message?.trim() ?? '';
          emit(
            SubscribePackageErrorState(
              message.isNotEmpty
                  ? message
                  : LocaleKeys.subscriptionRejected.tr(),
            ),
          );
          return;
        }
        purchasedThisVisit = true;
        emit(SubscribePackageSuccessState(model.message?.trim() ?? ''));
      },
    );
  }

  // ----- Transfer form -----

  /// Session-wide cache shared by every instance: the API is called once,
  /// later opens reuse it unless asked to refresh.
  static PaymentMethodsModel? _cachedMethods;

  /// Drops the cached payment methods so they are fetched again, e.g. in
  /// the new language after a language change.
  static void clearCache() => _cachedMethods = null;

  PaymentMethodsModel? _paymentMethodsModel;

  List<PaymentMethod> get paymentMethods =>
      _paymentMethodsModel?.data?.methods ?? const [];

  PaymentMethod? selectedMethod;

  void selectMethod(PaymentMethod method) {
    selectedMethod = method;
    emit(PaymentMethodSelectedState());
  }

  Future<void> getPaymentMethods({bool forceRefresh = false}) async {
    final cached = _cachedMethods ?? _paymentMethodsModel;
    if (!forceRefresh && cached != null) {
      // Still emits, so a fresh cubit (e.g. the add-ad sheet) renders them.
      _setPaymentMethods(cached, keepSelection: true);
      return;
    }
    emit(GetPaymentMethodsLoadingState());
    final result = await packagesRepo.getPaymentMethods();
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning(
          'PackagesCubit getPaymentMethods failed: ${failure.errMessage}',
        );
        emit(GetPaymentMethodsErrorState(failure.errMessage));
      },
      (model) {
        _cachedMethods = model;
        _setPaymentMethods(model, keepSelection: false);
      },
    );
  }

  void _setPaymentMethods(
    PaymentMethodsModel model, {
    required bool keepSelection,
  }) {
    _paymentMethodsModel = model;
    if (!keepSelection || selectedMethod == null) {
      selectedMethod = paymentMethods.isNotEmpty ? paymentMethods.first : null;
    }
    emit(GetPaymentMethodsSuccessState());
  }

  XFile? receiptImage;

  Future<void> pickReceipt(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null || isClosed) return;
    receiptImage = picked;
    emit(ReceiptPickedState());
  }

  /// Resets the receipt and the method before the transfer page opens.
  void clearTransferForm() {
    receiptImage = null;
    selectedMethod = paymentMethods.isNotEmpty ? paymentMethods.first : null;
  }
}
