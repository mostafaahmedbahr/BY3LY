import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'dart:io';

import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/addAdvertisements/data/models/ad_publishing_settings_model.dart';
import 'package:dartz/dartz.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/repos/add_advertisements_repos.dart';
import 'add_new_ad_states.dart';

/// Form state for the new unified create-ad screen.
///
/// Spec: name, description, price, discount, is_negotiable (1/0,
/// default 0), is_urgent (0/1), listing_type always "sale",
/// category + dependent sub-category, images[] (1..5), shipping_type
/// (free/paid), condition (new/used), city_id + center_id defaulting
/// to the user's own data but changeable in the form.
class AddNewAdCubit extends Cubit<AddNewAdStates> {
  AddNewAdCubit(this.addAdvertisementsRepos) : super(AddNewAdInit());

  static AddNewAdCubit get(BuildContext context) =>
      BlocProvider.of<AddNewAdCubit>(context);

  AddAdvertisementsRepos? addAdvertisementsRepos;

  final nameCon = TextEditingController();
  final descCon = TextEditingController();
  final priceCon = TextEditingController();
  final discountCon = TextEditingController();

  final ImagePicker picker = ImagePicker();
  List<File> images = [];
  static const int maxImages = 5;

  /// Ads are shown as small cards, so cap picked images before upload:
  /// less memory while previewing and a much smaller multipart body.
  static const double _maxImageDimension = 1280;
  static const int _imageQuality = 80;

  int? categoryId;
  int? subCategoryId;

  /// 1 = negotiable (قابل للتفاوض), 0 = fixed (default).
  int isNegotiable = 0;

  /// 1 = urgent, 0 = normal (default).
  int isUrgent = 0;

  /// 'free' (مجاني) or 'paid' (بتكلفة شحن). Default free.
  String shippingType = 'free';

  /// 'new' (جديد) or 'used' (مستعمل). Default new.
  String condition = 'new';

  int? cityId;
  int? centerId;

  /// Edit mode: id of the ad being edited + its current image urls.
  int? editingAdId;
  List<String> existingImages = [];

  bool get isEditMode => editingAdId != null;

  int get totalImagesCount => images.length + existingImages.length;

  /// Discount percentage calculated from the price and the discount amount.
  /// Returns null when price or discount is missing / invalid.
  double? get discountPercentage {
    final price = double.tryParse(priceCon.text.trim());
    final discount = double.tryParse(discountCon.text.trim());
    if (price == null || price <= 0 || discount == null || discount < 0) {
      return null;
    }
    return (discount / price) * 100;
  }

  /// Triggered on any form field change so the UI rebuilds
  /// (discount percentage, hero progress, ...).
  void notifyFormChanged() {
    emit(AddNewAdSelectionChanged());
  }

  @override
  Future<void> close() {
    nameCon.dispose();
    descCon.dispose();
    priceCon.dispose();
    discountCon.dispose();
    return super.close();
  }

  /// Pre-fill city/center from the user's profile data.
  void initLocation({int? defaultCityId, int? defaultCenterId}) {
    cityId ??= defaultCityId;
    centerId ??= defaultCenterId;
  }

  Future<void> pickFromCamera(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (totalImagesCount >= maxImages) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(LocaleKeys.maxImagesReached.tr(args: ['$maxImages'])),
        ),
      );
      return;
    }
    final x = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxImageDimension,
      maxHeight: _maxImageDimension,
      imageQuality: _imageQuality,
    );
    if (x != null) {
      images = [...images, File(x.path)];
      emit(AddNewAdImagesChanged());
    }
  }

  Future<void> pickImages(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final warning = SnackBar(
      content: Text(LocaleKeys.maxImagesReached.tr(args: ['$maxImages'])),
    );
    final selected = await picker.pickMultiImage(
      maxWidth: _maxImageDimension,
      maxHeight: _maxImageDimension,
      imageQuality: _imageQuality,
    );
    if (selected.isEmpty) return;
    final room = maxImages - totalImagesCount;
    if (room <= 0) {
      messenger.showSnackBar(warning);
      emit(AddNewAdImagesChanged());
      return;
    }
    images = [...images, ...selected.take(room).map((x) => File(x.path))];
    if (selected.length > room) {
      messenger.showSnackBar(warning);
    }
    emit(AddNewAdImagesChanged());
  }

  void removeImage(int index) {
    if (index < 0 || index >= images.length) return;
    images.removeAt(index);
    emit(AddNewAdImagesChanged());
  }

  void selectCategory(int? id) {
    categoryId = id;
    // Sub-category always depends on the chosen category.
    subCategoryId = null;
    emit(AddNewAdSelectionChanged());
  }

  void selectSubCategory(int? id) {
    subCategoryId = id;
    emit(AddNewAdSelectionChanged());
  }

  void toggleNegotiable(bool value) {
    isNegotiable = value ? 1 : 0;
    emit(AddNewAdSelectionChanged());
  }

  void toggleUrgent(bool value) {
    isUrgent = value ? 1 : 0;
    emit(AddNewAdSelectionChanged());
  }

  void selectShipping(String value) {
    shippingType = value;
    emit(AddNewAdSelectionChanged());
  }

  void selectCondition(String value) {
    condition = value;
    emit(AddNewAdSelectionChanged());
  }

  void selectCity(int? id) {
    cityId = id;
    // Center always depends on the chosen city.
    centerId = null;
    emit(AddNewAdSelectionChanged());
  }

  void selectCenter(int? id) {
    centerId = id;
    emit(AddNewAdSelectionChanged());
  }

  /// Pre-fill the form from an existing ad for editing.
  /// City/center fall back to the user's profile data when the ad
  /// doesn't carry them.
  void fillForEdit({
    required int adId,
    String? name,
    String? description,
    String? price,
    String? discount,
    int? negotiable,
    int? urgent,
    int? categoryId,
    int? subCategoryId,
    String? shipping,
    String? conditionValue,
    int? cityIdValue,
    int? centerIdValue,
    List<String> imageUrls = const [],
    int? profileCityId,
    int? profileCenterId,
  }) {
    editingAdId = adId;
    nameCon.text = name ?? '';
    descCon.text = description ?? '';
    priceCon.text = price ?? '';
    discountCon.text = discount ?? '';
    isNegotiable = negotiable ?? 0;
    isUrgent = urgent ?? 0;
    this.categoryId = categoryId;
    this.subCategoryId = subCategoryId;
    if (shipping == 'paid' || shipping == 'free') {
      shippingType = shipping!;
    }
    if (conditionValue == 'new' || conditionValue == 'used') {
      condition = conditionValue!;
    }
    cityId = cityIdValue ?? profileCityId;
    centerId = centerIdValue ?? profileCenterId;
    existingImages = imageUrls.where((u) => u.trim().isNotEmpty).toList();
  }

  void removeExistingImage(int index) {
    if (index < 0 || index >= existingImages.length) return;
    existingImages.removeAt(index);
    emit(AddNewAdImagesChanged());
  }

  /// Returns an error message key-free string when something is missing.
  String? validate() {
    if (totalImagesCount < 1) return 'imagesRequired';
    if (nameCon.text.trim().isEmpty) return 'nameRequired';
    if (descCon.text.trim().isEmpty) return 'descRequired';
    if (priceCon.text.trim().isEmpty) return 'priceRequired';
    if (categoryId == null) return 'categoryRequired';
    if (subCategoryId == null) return 'subCategoryRequired';
    if (cityId == null) return 'cityRequired';
    if (centerId == null) return 'centerRequired';
    return null;
  }

  Future<void> submit({
    String? paymentMethod,
    String? receiptPath,
    String? transferReference,
  }) async {
    emit(AddNewAdLoading());
    final result = await addAdvertisementsRepos!.addNewAd(
      name: nameCon.text.trim(),
      description: descCon.text.trim(),
      price: priceCon.text.trim(),
      discount: discountCon.text.trim().isEmpty
          ? null
          : discountCon.text.trim(),
      isNegotiable: isNegotiable,
      isUrgent: isUrgent,
      categoryId: categoryId!,
      subCategoryId: subCategoryId!,
      shippingType: shippingType,
      condition: condition,
      cityId: cityId!,
      centerId: centerId!,
      images: images,
      paymentMethod: paymentMethod,
      receiptPath: receiptPath,
      transferReference: transferReference,
    );
    return result.fold(
      (failure) {
        logWarning('AddNewAdCubit submit failed: ${failure.errMessage}');
        // The package/free ads ran out mid-flow → reopen the payment step.
        if (failure is ServerFailure &&
            failure.fieldErrors != null &&
            const [
              'payment_method',
              'receipt',
              'transfer_reference',
            ].any(failure.fieldErrors!.containsKey)) {
          emit(AddNewAdPaymentRequired(failure.errMessage));
          return;
        }
        emit(AddNewAdError(failure.errMessage));
      },
      (data) {
        if (data.status == true) {
          emit(AddNewAdSuccess(data.message));
          AdsChanges.notify();
        } else {
          emit(AddNewAdError(data.message ?? 'Something went wrong'));
        }
      },
    );
  }

  /// Whether publishing is still covered by the subscription package:
  /// `remaining_ads > 0` and `ends_at` hasn't arrived yet. In that case
  /// the ad is deducted from the package — no wallet/balance deduction.
  ///
  /// Returns null when the check itself failed so the caller can fall
  /// back to the profile package instead of forcing a payment.
  Future<bool?> isPublishingCovered() async {
    final result = await addAdvertisementsRepos!.getCurrentSubscription();
    return result.fold((_) => null, (subscription) => subscription.isCovered);
  }

  /// Fixed publishing fee shown in the payment step.
  Future<Either<Failure, AdPublishingSettingsModel>> loadPublishingSettings() {
    return addAdvertisementsRepos!.getAdPublishingSettings();
  }

  Future<void> submitEdit() async {
    final adId = editingAdId;
    if (adId == null) {
      emit(AddNewAdError(LocaleKeys.errorUnexpected.tr()));
      return;
    }
    emit(AddNewAdLoading());
    final result = await addAdvertisementsRepos!.editAd(
      adId: adId,
      name: nameCon.text.trim(),
      description: descCon.text.trim(),
      price: priceCon.text.trim(),
      discount: discountCon.text.trim().isEmpty
          ? null
          : discountCon.text.trim(),
      isNegotiable: isNegotiable,
      isUrgent: isUrgent,
      categoryId: categoryId!,
      subCategoryId: subCategoryId!,
      shippingType: shippingType,
      condition: condition,
      cityId: cityId!,
      centerId: centerId!,
      images: images,
    );
    return result.fold(
      (failure) {
        logWarning('AddNewAdCubit submitEdit failed: ${failure.errMessage}');
        emit(AddNewAdError(failure.errMessage));
      },
      (data) {
        if (data.status == true) {
          emit(AddNewAdSuccess(data.message));
          AdsChanges.notify();
        } else {
          emit(AddNewAdError(data.message ?? 'Something went wrong'));
        }
      },
    );
  }
}
