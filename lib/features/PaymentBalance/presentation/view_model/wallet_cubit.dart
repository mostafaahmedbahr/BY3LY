import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../lang/locale_keys.dart';
import '../../data/models/wallet_history_model.dart';
import '../../data/repos/wallet_repos.dart';
import '../../data/validators/top_up_amount.dart';
import 'wallet_states.dart';

class WalletCubit extends Cubit<WalletStates> {
  WalletCubit(this.walletRepos) : super(WalletInitState());

  static WalletCubit get(BuildContext context) => BlocProvider.of(context);

  final WalletRepos walletRepos;
  WalletHistoryModel? historyModel;

  List<WalletHistoryItem> get history => historyModel?.history ?? [];

  /// Guards against a second submission while one is still in flight.
  bool _topUpInFlight = false;

  /// Idempotency key for the current logical top-up. It is reused when the
  /// exact same request is retried (e.g. the response was lost), and replaced
  /// as soon as the amount/method/reference changes or a top-up succeeds.
  String? _activeIdempotencyKey;
  String? _activeRequestFingerprint;

  Future<void> getHistory() async {
    emit(GetWalletHistoryLoadingState());
    var result = await walletRepos.getHistory();
    return result.fold(
      (failure) {
        emit(GetWalletHistoryErrorState(failure.errMessage));
      },
      (data) {
        historyModel = data;
        emit(GetWalletHistorySuccessState(data));
      },
    );
  }

  /// Localized validation message shared with the confirm button / text field.
  static String amountErrorMessage(TopUpAmountError error) {
    switch (error) {
      case TopUpAmountError.empty:
      case TopUpAmountError.invalid:
        return LocaleKeys.enterValidAmount.tr();
      case TopUpAmountError.notPositive:
        return LocaleKeys.topUpAmountNotPositive.tr();
      case TopUpAmountError.belowMinimum:
        return LocaleKeys.topUpAmountBelowMinimum.tr().replaceAll(
              '{min}',
              TopUpAmount.minAmount.toStringAsFixed(
                TopUpAmount.maxFractionDigits,
              ),
            );
      case TopUpAmountError.aboveMaximum:
        return LocaleKeys.topUpAmountAboveMaximum.tr().replaceAll(
              '{max}',
              TopUpAmount.maxAmount.toStringAsFixed(
                TopUpAmount.maxFractionDigits,
              ),
            );
    }
  }

  Future<void> topUp({
    required String amount,
    required String paymentMethod,
    required String receiptPath,
    String? transferReference,
  }) async {
    // A double tap (or two callers) must never create two top-up requests.
    if (_topUpInFlight) return;

    final amountError = TopUpAmount.validate(amount);
    if (amountError != null) {
      emit(TopUpErrorState(amountErrorMessage(amountError)));
      return;
    }

    final normalizedAmount = TopUpAmount.normalize(amount);
    final fingerprint =
        '$normalizedAmount|$paymentMethod|${transferReference?.trim() ?? ''}';
    if (fingerprint != _activeRequestFingerprint ||
        _activeIdempotencyKey == null) {
      _activeIdempotencyKey = _generateIdempotencyKey();
      _activeRequestFingerprint = fingerprint;
    }
    final idempotencyKey = _activeIdempotencyKey!;

    _topUpInFlight = true;
    emit(TopUpLoadingState());
    try {
      var result = await walletRepos.topUp(
        amount: normalizedAmount,
        paymentMethod: paymentMethod,
        receiptPath: receiptPath,
        transferReference: transferReference,
        idempotencyKey: idempotencyKey,
      );
      result.fold<void>(
        (failure) {
          emit(TopUpErrorState(failure.errMessage));
        },
        (data) {
          // A 2xx response with status:false is not a confirmed deposit.
          if (data.status == false) {
            emit(
              TopUpErrorState(
                data.message?.trim().isNotEmpty ?? false
                    ? data.message!.trim()
                    : LocaleKeys.topUpRejected.tr(),
              ),
            );
            return;
          }
          // Only a confirmed top-up clears the key; the next submission gets
          // a fresh one.
          _activeIdempotencyKey = null;
          _activeRequestFingerprint = null;
          emit(TopUpSuccessState(data.message ?? ''));
        },
      );
    } finally {
      _topUpInFlight = false;
    }
  }

  /// 32 random hex characters, prefixed with a microsecond timestamp so keys
  /// stay unique even across restarts / devices.
  static String _generateIdempotencyKey() {
    final random = Random.secure();
    final randomHex = List<int>.generate(16, (_) => random.nextInt(256))
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${DateTime.now().microsecondsSinceEpoch.toRadixString(16)}-$randomHex';
  }
}
