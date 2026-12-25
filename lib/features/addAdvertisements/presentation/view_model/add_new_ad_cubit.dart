import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';

import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/ad_publishing_settings_model.dart';
import '../../data/models/ad_request.dart';
import '../../data/repos/add_advertisements_repos.dart';
import 'ad_form_step.dart';
import 'add_new_ad_states.dart';

/// The add / edit ad form: its fields, validation per wizard step, and
/// the create / edit requests.
class AddNewAdCubit extends Cubit<AddNewAdStates> {
  AddNewAdCubit(this.addAdvertisementsRepos, {ImagePicker? picker})
    : _picker = picker ?? ImagePicker(),
      super(AddNewAdInitialState());

  static const int maxImages = 5;

  /// How many images this form accepts.
  int get imagesLimit => maxImages;

  /// Ads are shown as small cards, so picked images are scaled down:
  /// less memory while previewing and a much smaller upload.
  static const double _maxImageDimension = 1280;
  static const int _imageQuality = 80;

  /// Field errors meaning the package ran out and payment is needed.
  static const _paymentFields = [
    'payment_method',
    'receipt',
    'transfer_reference',
  ];

  final AddAdvertisementsRepos addAdvertisementsRepos;
  final ImagePicker _picker;

  final nameCon = TextEditingController();
  final descCon = TextEditingController();
  final priceCon = TextEditingController();
  final discountCon = TextEditingController();

  /// Newly picked images.
  List<File> images = [];

  /// Edit mode: urls of the images already on the server.
  List<String> existingImages = [];

  /// Edit mode: every image the ad had when the form opened, oldest first.
  List<String> _originalImages = [];

  int? categoryId;
  int? subCategoryId;
  bool isNegotiable = false;
  bool isUrgent = false;

  /// 'free' or 'paid'.
  String shippingType = 'free';

  /// 'new' or 'used'.
  String condition = 'new';

  int? cityId;
  int? centerId;

  /// Id of the ad being edited; null when creating one.
  int? editingAdId;

  bool get isEditMode => editingAdId != null;
  bool get isSubmitting => state is AddNewAdSubmittingState;
  int get totalImagesCount => images.length + existingImages.length;
  bool get canAddImages => totalImagesCount < imagesLimit;

  double? get _price => double.tryParse(priceCon.text.trim());

  /// Discount as a percentage of the price; null when either is invalid.
  double? get discountPercentage {
    final price = _price;
    final discount = double.tryParse(discountCon.text.trim());
    if (price == null || price <= 0 || discount == null || discount < 0) {
      return null;
    }
    return discount / price * 100;
  }

  /// Rebuilds the form after a text field changed.
  void notifyFormChanged() => _changed();

  /// Defaults the location to the user's own city / center.
  void initLocation({int? defaultCityId, int? defaultCenterId}) {
    cityId ??= defaultCityId;
    centerId ??= defaultCenterId;
  }

  /// Pre-fills the form with [ad]. City and center fall back to the
  /// user's profile when the ad doesn't carry them.
  void fillFromAd(Ads ad, {int? profileCityId, int? profileCenterId}) {
    editingAdId = ad.id ?? 0;
    nameCon.text = ad.name ?? '';
    final desc = ad.desc?.trim() ?? '';
    descCon.text = desc.isNotEmpty ? ad.desc! : (ad.description ?? '');
    priceCon.text = ad.price ?? '';
    discountCon.text = ad.discount?.toString() ?? '';
    isNegotiable = ad.isNegotiable == true;
    isUrgent = ad.isUrgent == true;
    categoryId = ad.categoryId;
    subCategoryId = ad.subCategoryId;
    final shipping = ad.shippingType?.toString();
    if (shipping == 'free' || shipping == 'paid') shippingType = shipping!;
    final adCondition = ad.condition?.toString();
    if (adCondition == 'new' || adCondition == 'used') {
      condition = adCondition!;
    }
    cityId = asIntOrNull(ad.cityId) ?? profileCityId;
    centerId = asIntOrNull(ad.centerId) ?? profileCenterId;
    existingImages = [
      for (final image in ad.images ?? const <Images>[])
        if (image.image?.trim().isNotEmpty ?? false) image.image!.trim(),
    ];
    // The server lists the newest first; uploading in id order keeps the
    // order of the images the same after every edit.
    final oldestFirst = [...?ad.images]
      ..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
    _originalImages = [
      for (final image in oldestFirst)
        if (image.image?.trim().isNotEmpty ?? false) image.image!.trim(),
    ];
  }

  /// The old images to upload again: those not removed, or none when the
  /// images did not change (see [AdRequest.keptImageUrls]).
  List<String> get _keptImageUrls {
    final changed =
        images.isNotEmpty || existingImages.length != _originalImages.length;
    if (!changed) return const [];
    return _originalImages.where(existingImages.contains).toList();
  }

  /// Adds images from [source], up to [imagesLimit] in total. Returns true
  /// when the limit kept some (or all) of them out.
  Future<bool> addImages(ImageSource source) async {
    final room = imagesLimit - totalImagesCount;
    if (room <= 0) return true;

    final List<XFile> picked;
    try {
      picked = source == ImageSource.camera
          ? [?await _pickOne(source)]
          : await _picker.pickMultiImage(
              maxWidth: _maxImageDimension,
              maxHeight: _maxImageDimension,
              imageQuality: _imageQuality,
            );
    } catch (e) {
      logWarning('AddNewAdCubit addImages failed: $e');
      return false;
    }
    if (picked.isEmpty || isClosed) return false;

    images = [...images, ...picked.take(room).map((x) => File(x.path))];
    _changed();
    return picked.length > room;
  }

  Future<XFile?> _pickOne(ImageSource source) => _picker.pickImage(
    source: source,
    maxWidth: _maxImageDimension,
    maxHeight: _maxImageDimension,
    imageQuality: _imageQuality,
  );

  void removeImage(int index) {
    if (index < 0 || index >= images.length) return;
    images = [...images]..removeAt(index);
    _changed();
  }

  void removeExistingImage(int index) {
    if (index < 0 || index >= existingImages.length) return;
    existingImages = [...existingImages]..removeAt(index);
    _changed();
  }

  /// The sub-category depends on the category, so it is reset.
  void selectCategory(int? id) {
    categoryId = id;
    subCategoryId = null;
    _changed();
  }

  void selectSubCategory(int? id) {
    subCategoryId = id;
    _changed();
  }

  void toggleNegotiable(bool value) {
    isNegotiable = value;
    _changed();
  }

  void toggleUrgent(bool value) {
    isUrgent = value;
    _changed();
  }

  void selectShipping(String value) {
    shippingType = value;
    _changed();
  }

  void selectCondition(String value) {
    condition = value;
    _changed();
  }

  /// The center depends on the city, so it is reset.
  void selectCity(int? id) {
    cityId = id;
    centerId = null;
    _changed();
  }

  void selectCenter(int? id) {
    centerId = id;
    _changed();
  }

  /// What is still missing in [step], or null when it is complete.
  AdFormError? validateStep(AdFormStep step) {
    switch (step) {
      case AdFormStep.category:
        if (categoryId == null) return AdFormError.categoryRequired;
        if (subCategoryId == null) return AdFormError.subCategoryRequired;
      case AdFormStep.details:
        if (nameCon.text.trim().isEmpty) return AdFormError.nameRequired;
        if (descCon.text.trim().isEmpty) return AdFormError.descRequired;
      case AdFormStep.price:
        if ((_price ?? 0) <= 0) return AdFormError.priceRequired;
      case AdFormStep.images:
        if (totalImagesCount < 1) return AdFormError.imagesRequired;
      case AdFormStep.shipping:
        // Shipping type and condition always have a value.
        break;
      case AdFormStep.location:
        if (cityId == null) return AdFormError.cityRequired;
        if (centerId == null) return AdFormError.centerRequired;
    }
    return null;
  }

  /// The first thing missing in the whole form, or null.
  AdFormError? validate() {
    for (final step in AdFormStep.values) {
      final error = validateStep(step);
      if (error != null) return error;
    }
    return null;
  }

  /// Publishes a new ad. [payment] is omitted when the package covers it.
  Future<void> submit({AdPayment? payment}) async {
    final request = _buildRequest();
    if (request == null) return;
    emit(AddNewAdSubmittingState());
    final result = await addAdvertisementsRepos.addNewAd(
      request,
      payment: payment,
    );
    handleResult('submit', result, detectPaymentRequired: true);
  }

  /// Saves the changes to the ad being edited.
  Future<void> submitEdit() async {
    final adId = editingAdId;
    if (adId == null) return;
    final request = _buildRequest();
    if (request == null) return;
    emit(AddNewAdSubmittingState());
    final result = await addAdvertisementsRepos.editAd(adId, request);
    handleResult('submitEdit', result);
  }

  /// The publishing fee shown in the payment step.
  Future<Either<Failure, AdPublishingSettingsModel>> loadPublishingSettings() =>
      addAdvertisementsRepos.getAdPublishingSettings();

  /// Null while submitting or when the form is incomplete, so a request is
  /// never sent twice or with missing ids.
  AdRequest? _buildRequest() {
    if (isSubmitting) return null;
    final error = validate();
    if (error != null) {
      logWarning('AddNewAdCubit: form is incomplete ($error)');
      return null;
    }
    final discount = discountCon.text.trim();
    return AdRequest(
      name: nameCon.text.trim(),
      description: descCon.text.trim(),
      price: priceCon.text.trim(),
      discount: discount.isEmpty ? null : discount,
      isNegotiable: isNegotiable,
      isUrgent: isUrgent,
      categoryId: categoryId!,
      subCategoryId: subCategoryId!,
      shippingType: shippingType,
      condition: condition,
      cityId: cityId!,
      centerId: centerId!,
      images: images,
      keptImageUrls: isEditMode ? _keptImageUrls : const [],
    );
  }

  /// Emits the outcome of a create / edit request.
  @protected
  void handleResult(
    String action,
    Either<Failure, GeneralModel> result, {
    bool detectPaymentRequired = false,
  }) {
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('AddNewAdCubit $action failed: ${failure.errMessage}');
        final fields = failure is ServerFailure ? failure.fieldErrors : null;
        if (detectPaymentRequired &&
            fields != null &&
            _paymentFields.any(fields.containsKey)) {
          emit(AddNewAdPaymentRequiredState(failure.errMessage));
        } else {
          emit(AddNewAdErrorState(failure.errMessage));
        }
      },
      (model) {
        if (model.status != true) {
          emit(
            AddNewAdErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        emit(AddNewAdSuccessState(model.message));
        notifySaved();
      },
    );
  }

  /// Tells the rest of the app that the user's data changed.
  @protected
  void notifySaved() => AdsChanges.notify();

  void _changed() {
    if (!isClosed) emit(AddNewAdFormChangedState());
  }

  @override
  Future<void> close() {
    nameCon.dispose();
    descCon.dispose();
    priceCon.dispose();
    discountCon.dispose();
    return super.close();
  }
}

/// Loose int coercion: ids may arrive as int, double or String.
int? asIntOrNull(dynamic value) => switch (value) {
  final int v => v,
  final double v => v.toInt(),
  final String v => int.tryParse(v),
  _ => null,
};
