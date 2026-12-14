abstract class AdvertisementsStates {}

class AdvertisementsInitState extends AdvertisementsStates {
  @override
  String toString() => 'AdvertisementsInitState';
}

/// The selected tab or the search query changed.
class AdsFilterChangedState extends AdvertisementsStates {
  @override
  String toString() => 'AdsFilterChangedState';
}

// ----------------------------------------------------------------- list ---

/// First page is loading; the list shows a skeleton.
class MyAdsLoadingState extends AdvertisementsStates {
  @override
  String toString() => 'MyAdsLoadingState';
}

class MyAdsSuccessState extends AdvertisementsStates {
  @override
  String toString() => 'MyAdsSuccessState';
}

class MyAdsErrorState extends AdvertisementsStates {
  MyAdsErrorState(this.error);
  final String error;

  @override
  String toString() => 'MyAdsErrorState(error: $error)';
}

/// A following page is loading; loaded ads stay visible with a footer
/// spinner.
class MyAdsLoadingMoreState extends AdvertisementsStates {
  @override
  String toString() => 'MyAdsLoadingMoreState';
}

/// A following page failed; loaded ads stay visible and the footer offers
/// a retry.
class MyAdsLoadMoreErrorState extends AdvertisementsStates {
  MyAdsLoadMoreErrorState(this.error);
  final String error;

  @override
  String toString() => 'MyAdsLoadMoreErrorState(error: $error)';
}

// -------------------------------------------------------- ad actions ---

/// A state about one ad (delete or pause/resume).
abstract class AdActionState extends AdvertisementsStates {
  AdActionState(this.adId);
  final int adId;
}

class DeleteAdLoadingState extends AdActionState {
  DeleteAdLoadingState(super.adId);

  @override
  String toString() => 'DeleteAdLoadingState(adId: $adId)';
}

class DeleteAdSuccessState extends AdActionState {
  DeleteAdSuccessState(super.adId, this.message);
  final String? message;

  @override
  String toString() => 'DeleteAdSuccessState(adId: $adId)';
}

class DeleteAdErrorState extends AdActionState {
  DeleteAdErrorState(super.adId, this.error);
  final String error;

  @override
  String toString() => 'DeleteAdErrorState(adId: $adId, error: $error)';
}

/// [pause] is true for "pause" and false for "resume".
class PauseResumeAdLoadingState extends AdActionState {
  PauseResumeAdLoadingState(super.adId, {required this.pause});
  final bool pause;

  @override
  String toString() => 'PauseResumeAdLoadingState(adId: $adId, pause: $pause)';
}

class PauseResumeAdSuccessState extends AdActionState {
  PauseResumeAdSuccessState(super.adId, this.isPaused, this.message);

  /// New backend value of `is_paused` (true = paused / غير نشط).
  final bool isPaused;
  final String? message;

  @override
  String toString() =>
      'PauseResumeAdSuccessState(adId: $adId, isPaused: $isPaused)';
}

class PauseResumeAdErrorState extends AdActionState {
  PauseResumeAdErrorState(super.adId, this.error);
  final String error;

  @override
  String toString() => 'PauseResumeAdErrorState(adId: $adId, error: $error)';
}
