import 'dart:math';

import 'package:by3ly/core/extensions/log.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../lang/locale_keys.dart';
import '../../data/models/top_up_request.dart';
import '../../data/models/wallet_history_model.dart';
import '../../data/repos/wallet_repo.dart';
import '../../data/validators/top_up_amount.dart';
import 'wallet_states.dart';

/// The wallet history, and the transfer top-up (used by the transfer page
/// in top-up mode). The balance itself lives on the profile.
class WalletCubit extends Cubit<WalletStates> {
  WalletCubit(this.walletRepo) : super(WalletInitialState());

  static WalletCubit get(BuildContext context) =>
      BlocProvider.of<WalletCubit>(context);

  final WalletRepo walletRepo;

  // ----- History -----

  WalletHistoryModel? _historyModel;

  List<WalletHistoryItem> get history => _historyModel?.history ?? const [];

  Future<void> getHistory() async {
    emit(GetWalletHistoryLoadingState());
    final result = await walletRepo.getHistory();
    if (isClosed) return;
    result.fold(
      (failure) {
        logWarning('WalletCubit getHistory failed: ${failure.errMessage}');
        emit(GetWalletHistoryErrorState(failure.errMessage));
      },
      (model) {
        _historyModel = model;
        emit(GetWalletHistorySuccessState());
      },
    );
  }

  // ----- Top-up -----

  bool _isToppingUp = false;

  /// True while a top-up is in flight; a second one is ignored meanwhile.
  bool get isToppingUp => _isToppingUp;

  /// Idempotency key for the current logical top-up. It is reused when the
  /// exact same request is retried (e.g. the response was lost), and
  /// replaced as soon as the amount / method / reference changes or a
  /// top-up succeeds.
  String? _activeIdempotencyKey;
  String? _activeFingerprint;

  /// Localized validation message, shared with the transfer page.
  static String amountErrorMessage(TopUpAmountError error) {
    String bound(double value) =>
        value.toStringAsFixed(TopUpAmount.maxFractionDigits);
    return switch (error) {
      TopUpAmountError.empty ||
      TopUpAmountError.invalid => LocaleKeys.enterValidAmount.tr(),
      TopUpAmountError.notPositive => LocaleKeys.topUpAmountNotPositive.tr(),
      TopUpAmountError.belowMinimum =>
        LocaleKeys.topUpAmountBelowMinimum.tr().replaceAll(
          '{min}',
          bound(TopUpAmount.minAmount),
        ),
      TopUpAmountError.aboveMaximum =>
        LocaleKeys.topUpAmountAboveMaximum.tr().replaceAll(
          '{max}',
          bound(TopUpAmount.maxAmount),
        ),
    };
  }

  Future<void> topUp({
    required String amount,
    required String paymentMethod,
    required String receiptPath,
    String? transferReference,
  }) async {
    // A double tap (or two callers) must never create two top-up requests.
    if (_isToppingUp) return;

    final amountError = TopUpAmount.validate(amount);
    if (amountError != null) {
      emit(TopUpErrorState(amountErrorMessage(amountError)));
      return;
    }

    final request = _requestFor(
      amount: TopUpAmount.normalize(amount),
      paymentMethod: paymentMethod,
      receiptPath: receiptPath,
      transferReference: transferReference,
    );

    _isToppingUp = true;
    emit(TopUpSubmittingState());
    try {
      final result = await walletRepo.topUp(request);
      if (isClosed) return;
      result.fold(
        (failure) {
          logWarning('WalletCubit topUp failed: ${failure.errMessage}');
          emit(TopUpErrorState(failure.errMessage));
        },
        (model) {
          // A 2xx response with status:false is not a confirmed deposit.
          if (model.status == false) {
            final message = model.message?.trim() ?? '';
            emit(
              TopUpErrorState(
                message.isNotEmpty ? message : LocaleKeys.topUpRejected.tr(),
              ),
            );
            return;
          }
          // Only a confirmed top-up clears the key; the next one gets a
          // fresh key.
          _activeIdempotencyKey = null;
          _activeFingerprint = null;
          emit(TopUpSuccessState(model.message?.trim() ?? ''));
        },
      );
    } finally {
      _isToppingUp = false;
    }
  }

  /// Builds the request, reusing the active idempotency key when it is the
  /// same logical top-up as the last attempt.
  TopUpRequest _requestFor({
    required String amount,
    required String paymentMethod,
    required String receiptPath,
    String? transferReference,
  }) {
    TopUpRequest build(String key) => TopUpRequest(
      amount: amount,
      paymentMethod: paymentMethod,
      receiptPath: receiptPath,
      transferReference: transferReference,
      idempotencyKey: key,
    );

    final fingerprint = build('').fingerprint;
    final key = fingerprint == _activeFingerprint
        ? _activeIdempotencyKey
        : null;
    if (key != null) return build(key);

    final freshKey = _generateIdempotencyKey();
    _activeIdempotencyKey = freshKey;
    _activeFingerprint = fingerprint;
    return build(freshKey);
  }

  /// 32 random hex characters, prefixed with a microsecond timestamp so
  /// keys stay unique even across restarts and devices.
  static String _generateIdempotencyKey() {
    final random = Random.secure();
    final randomHex = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    return '$timestamp-$randomHex';
  }
}
