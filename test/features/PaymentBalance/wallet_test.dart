import 'dart:async';
import 'dart:ui' show Locale;

import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/PaymentBalance/data/models/wallet_history_model.dart';
import 'package:by3ly/features/PaymentBalance/data/models/top_up_request.dart';
import 'package:by3ly/features/PaymentBalance/data/repos/wallet_repo.dart';
import 'package:by3ly/features/PaymentBalance/data/validators/top_up_amount.dart';
import 'package:by3ly/features/PaymentBalance/presentation/view_model/wallet_cubit.dart';
import 'package:by3ly/features/PaymentBalance/presentation/view_model/wallet_states.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart' show Localization;
// ignore: implementation_imports
import 'package:easy_localization/src/translations.dart' show Translations;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeWalletRepo implements WalletRepo {
  int getHistoryCalls = 0;
  int topUpCalls = 0;

  bool failGetHistory = false;
  bool failTopUp = false;
  bool holdTopUp = false;

  TopUpRequest? lastRequest;
  final List<String> idempotencyKeys = [];

  Completer<Either<Failure, GeneralModel>>? topUpGate;

  @override
  Future<Either<Failure, WalletHistoryModel>> getHistory() async {
    getHistoryCalls++;
    if (failGetHistory) return Left(ServerFailure('offline'));
    return Right(
      WalletHistoryModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': [
          {
            'id': 1,
            'amount': 1500,
            'type': 'credit',
            'type_label': 'إيداع',
            'status': 'pending',
            'created_at': '2026-11-01 10:00:00',
            'payment_method': 'vodafone_cash',
          },
          {
            'id': 2,
            'amount': 500,
            'type': 'debit',
            'type_label': 'خصم',
            'status': 'approved',
            'created_at': '2026-10-25 09:00:00',
            'payment_method': 'wallet',
          },
        ],
      }),
    );
  }

  @override
  Future<Either<Failure, GeneralModel>> topUp(TopUpRequest request) async {
    topUpCalls++;
    lastRequest = request;
    idempotencyKeys.add(request.idempotencyKey);
    if (holdTopUp) {
      topUpGate = Completer<Either<Failure, GeneralModel>>();
      return topUpGate!.future;
    }
    if (failTopUp) return Left(ServerFailure('rejected'));
    return Right(GeneralModel(status: true, message: 'تم استلام طلب الشحن'));
  }

  void completeTopUp(Either<Failure, GeneralModel> result) {
    topUpGate!.complete(result);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    // The app supplies CodegenLoader through the EasyLocalization widget; in
    // a pure cubit test there is no widget, so load the translations directly.
    final ar = await const CodegenLoader().load('', const Locale('ar'));
    Localization.load(const Locale('ar'), translations: Translations(ar));
  });

  group('TopUpAmount validation', () {
    test('accepts bounded positive amounts with up to 2 decimals', () {
      for (final value in ['1', '1.5', '100.00', '100000', '100000.00']) {
        expect(TopUpAmount.validate(value), isNull, reason: value);
      }
    });

    test('rejects zero, negative, tiny, unbounded and malformed amounts', () {
      final rejected = <String, TopUpAmountError>{
        '': TopUpAmountError.empty,
        '-1': TopUpAmountError.invalid,
        '0': TopUpAmountError.notPositive,
        '0.0': TopUpAmountError.notPositive,
        '0.5': TopUpAmountError.belowMinimum,
        '0.001': TopUpAmountError.invalid,
        '100000.01': TopUpAmountError.aboveMaximum,
        '1e3': TopUpAmountError.invalid,
        '1,000': TopUpAmountError.invalid,
        'abc': TopUpAmountError.invalid,
        'NaN': TopUpAmountError.invalid,
        'Infinity': TopUpAmountError.invalid,
      };
      rejected.forEach((value, expected) {
        expect(TopUpAmount.validate(value), expected, reason: value);
      });
    });

    test('normalizes to a 2-decimal wire value', () {
      expect(TopUpAmount.normalize('250'), '250.00');
      expect(TopUpAmount.normalize('0.50'), '0.50');
    });

    test('localized messages include the configured bounds', () {
      expect(
        WalletCubit.amountErrorMessage(TopUpAmountError.belowMinimum),
        contains('1.00'),
      );
      expect(
        WalletCubit.amountErrorMessage(TopUpAmountError.aboveMaximum),
        contains('100000.00'),
      );
    });
  });

  group('WalletHistoryModel parsing', () {
    test('envelope list parses and status variants work', () {
      final model = WalletHistoryModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': [
          {'id': 1, 'amount': 100, 'type': 'credit'},
          {'id': 2, 'amount': 50, 'type': 'debit'},
        ],
      });
      expect(model.status, isTrue);
      expect(model.history?.length, 2);
      expect(model.history?.first.id, 1);
    });

    test('data as map with transactions key parses', () {
      final model = WalletHistoryModel.fromJson({
        'status': 1,
        'data': {
          'transactions': [
            {'id': 9, 'amount': '75.5', 'type': 'credit'},
          ],
        },
      });
      expect(model.status, isTrue);
      expect(model.history?.length, 1);
      expect(model.history?.single.amount, 75.5);
    });

    test('status variants 0/"true"/"1" parse', () {
      expect(WalletHistoryModel.fromJson({'status': 1}).status, isTrue);
      expect(WalletHistoryModel.fromJson({'status': '1'}).status, isTrue);
      expect(WalletHistoryModel.fromJson({'status': 'true'}).status, isTrue);
      expect(WalletHistoryModel.fromJson({'status': 0}).status, isFalse);
    });

    test('isCredit classification handles debit/credit/arabic keywords', () {
      expect(WalletHistoryItem.fromJson({'type': 'debit'}).isCredit, isFalse);
      expect(
        WalletHistoryItem.fromJson({'type': 'withdraw'}).isCredit,
        isFalse,
      );
      expect(WalletHistoryItem.fromJson({'type': 'خصم'}).isCredit, isFalse);
      expect(WalletHistoryItem.fromJson({'type': 'credit'}).isCredit, isTrue);
      expect(WalletHistoryItem.fromJson({'type': 'topup'}).isCredit, isTrue);
    });

    test('transactionStatus reads English and Arabic keywords', () {
      WalletTransactionStatus statusOf(Map<String, dynamic> json) =>
          WalletHistoryItem.fromJson(json).transactionStatus;
      expect(
        statusOf({'status': 'approved'}),
        WalletTransactionStatus.approved,
      );
      expect(
        statusOf({'status_label': 'مرفوض'}),
        WalletTransactionStatus.rejected,
      );
      expect(
        statusOf({'status': 'under_review'}),
        WalletTransactionStatus.pending,
      );
      expect(statusOf({'status': 'x'}), WalletTransactionStatus.unknown);
      expect(statusOf({}), WalletTransactionStatus.unknown);
    });

    test('camelCase keys and dateLabel / hasReceipt', () {
      final item = WalletHistoryItem.fromJson({
        'balance': '20',
        'createdAt': '2026-11-01T10:00:00Z',
        'receiptUrl': ' https://x/r.jpg ',
        'paymentMethod': 'instapay',
      });
      expect(item.amount, 20);
      expect(item.dateLabel, '2026-11-01');
      expect(item.hasReceipt, isTrue);
      expect(item.paymentMethod, 'instapay');
      expect(WalletHistoryItem.fromJson({}).dateLabel, '');
      expect(WalletHistoryItem.fromJson({}).hasReceipt, isFalse);
    });

    test('junk entries in the list are skipped, not crashing', () {
      final model = WalletHistoryModel.fromJson({
        'status': true,
        'data': [
          {'id': 1},
          '{not json yet}',
          42,
          {'id': 2},
        ],
      });
      expect(model.history?.length, 2);
    });
  });

  group('TopUpRequest', () {
    test('fields omit a blank reference and trim a real one', () {
      const blank = TopUpRequest(
        amount: '10.00',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/r.jpg',
        idempotencyKey: 'k',
        transferReference: '  ',
      );
      expect(blank.toFields().containsKey('transfer_reference'), isFalse);
      expect(blank.toFields()['idempotency_key'], 'k');

      const withRef = TopUpRequest(
        amount: '10.00',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/r.jpg',
        idempotencyKey: 'k',
        transferReference: ' REF ',
      );
      expect(withRef.toFields()['transfer_reference'], 'REF');
      expect(withRef.fingerprint, '10.00|instapay|REF');
    });
  });

  group('WalletCubit', () {
    test('getHistory success emits success with parsed list', () async {
      final repo = FakeWalletRepo();
      final cubit = WalletCubit(repo);

      await cubit.getHistory();

      expect(repo.getHistoryCalls, 1);
      expect(cubit.state, isA<GetWalletHistorySuccessState>());
      expect(cubit.history.length, 2);
    });

    test('getHistory failure emits error with message', () async {
      final repo = FakeWalletRepo()..failGetHistory = true;
      final cubit = WalletCubit(repo);

      await cubit.getHistory();

      expect(cubit.state, isA<GetWalletHistoryErrorState>());
      expect((cubit.state as GetWalletHistoryErrorState).error, 'offline');
    });

    test('topUp success passes the reference through to repo', () async {
      final repo = FakeWalletRepo();
      final cubit = WalletCubit(repo);

      await cubit.topUp(
        amount: '250',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/receipt.jpg',
        transferReference: 'REF123',
      );

      expect(repo.topUpCalls, 1);
      expect(repo.lastRequest?.paymentMethod, 'instapay');
      expect(repo.lastRequest?.amount, '250.00');
      expect(repo.lastRequest?.transferReference, 'REF123');
      expect(repo.lastRequest?.idempotencyKey, isNotEmpty);
      expect(cubit.state, isA<TopUpSuccessState>());
    });

    test('topUp failure surfaces error', () async {
      final repo = FakeWalletRepo()..failTopUp = true;
      final cubit = WalletCubit(repo);

      await cubit.topUp(
        amount: '100',
        paymentMethod: 'wallet',
        receiptPath: '/tmp/r.jpg',
      );

      expect(cubit.state, isA<TopUpErrorState>());
      expect((cubit.state as TopUpErrorState).error, 'rejected');
    });

    test('invalid amounts are rejected before any request is made', () async {
      for (final amount in ['-1', '0', '0.5', '0.001', '1e3', '100000.01']) {
        final repo = FakeWalletRepo();
        final cubit = WalletCubit(repo);

        await cubit.topUp(
          amount: amount,
          paymentMethod: 'instapay',
          receiptPath: '/tmp/r.jpg',
        );

        expect(repo.topUpCalls, 0, reason: amount);
        expect(cubit.state, isA<TopUpErrorState>(), reason: amount);
      }
    });

    test('a second call while one is in flight is ignored', () async {
      final repo = FakeWalletRepo()..holdTopUp = true;
      final cubit = WalletCubit(repo);

      final first = cubit.topUp(
        amount: '100',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/r.jpg',
      );
      await cubit.topUp(
        amount: '100',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/r.jpg',
      );

      expect(repo.topUpCalls, 1);
      expect(cubit.state, isA<TopUpSubmittingState>());

      repo.completeTopUp(Right(GeneralModel(status: true, message: 'ok')));
      await first;

      expect(repo.topUpCalls, 1);
      expect(cubit.state, isA<TopUpSuccessState>());
    });

    test('retrying the same request reuses the idempotency key', () async {
      final repo = FakeWalletRepo()..failTopUp = true;
      final cubit = WalletCubit(repo);

      for (var i = 0; i < 2; i++) {
        await cubit.topUp(
          amount: '100',
          paymentMethod: 'instapay',
          receiptPath: '/tmp/r.jpg',
          transferReference: 'REF1',
        );
      }

      expect(repo.topUpCalls, 2);
      expect(repo.idempotencyKeys[0], repo.idempotencyKeys[1]);
    });

    test('a different amount gets a new idempotency key', () async {
      final repo = FakeWalletRepo()..failTopUp = true;
      final cubit = WalletCubit(repo);

      await cubit.topUp(
        amount: '100',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/r.jpg',
      );
      await cubit.topUp(
        amount: '200',
        paymentMethod: 'instapay',
        receiptPath: '/tmp/r.jpg',
      );

      expect(repo.idempotencyKeys[0], isNot(repo.idempotencyKeys[1]));
    });

    test(
      'the next top-up after a success gets a new idempotency key',
      () async {
        final repo = FakeWalletRepo();
        final cubit = WalletCubit(repo);

        await cubit.topUp(
          amount: '100',
          paymentMethod: 'instapay',
          receiptPath: '/tmp/r.jpg',
        );
        await cubit.topUp(
          amount: '100',
          paymentMethod: 'instapay',
          receiptPath: '/tmp/r.jpg',
        );

        expect(repo.topUpCalls, 2);
        expect(repo.idempotencyKeys[0], isNot(repo.idempotencyKeys[1]));
      },
    );
  });
}
