import 'package:by3ly/core/app_services/local_services/wanted_changes.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/ad_form_step.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_cubit.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';

import '../../data/models/wanted_request.dart';
import '../../data/repos/wanted_repo.dart';

/// The "add request" form: the ad form (so its category, images and location
/// fields are reused as they are) without price, shipping or payment.
class AddWantedCubit extends AddNewAdCubit {
  AddWantedCubit(
    this._wantedRepo,
    super.addAdvertisementsRepos, {
    super.picker,
  });

  final WantedRepo _wantedRepo;

  @override
  int get imagesLimit => 10;

  /// Photos are optional and there is no price.
  @override
  AdFormError? validateStep(AdFormStep step) => switch (step) {
    AdFormStep.price || AdFormStep.images => null,
    _ => super.validateStep(step),
  };

  Future<void> submitWanted() async {
    if (isSubmitting || validate() != null) return;
    emit(AddNewAdSubmittingState());
    final result = await _wantedRepo.addWanted(
      WantedRequest(
        name: nameCon.text.trim(),
        description: descCon.text.trim(),
        categoryId: categoryId!,
        subCategoryId: subCategoryId!,
        cityId: cityId!,
        centerId: centerId!,
        images: images,
      ),
    );
    handleResult('submitWanted', result);
  }

  @override
  void notifySaved() => WantedChanges.notify();
}
