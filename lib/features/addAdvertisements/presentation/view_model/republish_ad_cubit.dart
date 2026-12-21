import '../../data/models/ad_request.dart';
import 'add_new_ad_cubit.dart';
import 'add_new_ad_states.dart';

/// Republishes the expired ad [adId]. It shares the publishing states and
/// payment rules, so the ad payment sheet works with it as it is.
class RepublishAdCubit extends AddNewAdCubit {
  RepublishAdCubit(super.addAdvertisementsRepos, {required this.adId});

  final int adId;

  @override
  Future<void> submit({AdPayment? payment}) async {
    if (isSubmitting) return;
    emit(AddNewAdSubmittingState());
    final result = await addAdvertisementsRepos.republishAd(
      adId,
      payment: payment,
    );
    handleResult('republish', result, detectPaymentRequired: true);
  }
}
