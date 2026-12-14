import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/reportProduct/data/report_product_models/add_complaint_model.dart';
import 'package:by3ly/features/reportProduct/data/report_product_models/report_model.dart';
import 'package:by3ly/features/reportProduct/data/report_product_models/report_product_model.dart';
import 'package:by3ly/features/reportProduct/data/report_product_repos/report_product_repos.dart';
import 'package:by3ly/features/reportProduct/presentation/view_model/report_form_cubit.dart';
import 'package:by3ly/features/reportProduct/presentation/view_model/report_form_states.dart';
import 'package:by3ly/features/reportProduct/presentation/view_model/report_product_cubit.dart';
import 'package:by3ly/features/reportProduct/presentation/view_model/report_product_states.dart';
import 'package:by3ly/features/reportProduct/presentation/view_model/report_reason.dart';
import 'package:by3ly/features/reportProduct/presentation/views/report_product_widgets/report_product_view_body.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final Map<String, dynamic> _complaintsJson = {
  'status': true,
  'message': 'ok',
  'data': {
    'complaints': [
      {'id': 1, 'text': 'احتيال ونصب'},
      {'id': 2, 'text': 'محتوى غير لائق'},
      {'id': '3', 'text': 'إعلان مضلل'},
      'garbage-entry',
    ],
  },
};

final Map<String, dynamic> _reasonsJson = {
  'status': true,
  'message': 'ok',
  'data': {
    'reasons': [
      {'id': 'r1', 'name': 'احتيال'},
      {'id': 'r2', 'name': 'محتوى غير لائق'},
    ],
  },
};

class FakeReportProductsRepos implements ReportProductsRepos {
  int getComplaintsTypesCalls = 0;
  int addComplaintCalls = 0;
  int getReportReasonsCalls = 0;
  int reportAdCalls = 0;

  bool complaintsShouldFail = false;
  bool addComplaintShouldFail = false;
  bool reasonsShouldFail = false;
  bool reportAdShouldFail = false;

  int? lastComplaintId;
  String? lastReportReason;
  String? lastReportDescription;

  @override
  Future<Either<Failure, ReportProductComplaintsTypesModel>>
  getComplaintsTypes() async {
    getComplaintsTypesCalls++;
    if (complaintsShouldFail) {
      return Left(ServerFailure('fetch failed'));
    }
    return Right(
      ReportProductComplaintsTypesModel.fromJson(
        Map<String, dynamic>.from(_complaintsJson),
      ),
    );
  }

  @override
  Future<Either<Failure, AddComplaintModel>> addComplaint({
    int? sellerId,
    int? productId,
    required String message,
    required int complaintId,
  }) async {
    addComplaintCalls++;
    lastComplaintId = complaintId;
    if (addComplaintShouldFail) {
      return Left(ServerFailure('submit failed'));
    }
    return Right(
      AddComplaintModel.fromJson({
        'status': true,
        'number': 1,
        'message': 'تم استلام البلاغ',
      }),
    );
  }

  @override
  Future<Either<Failure, ReportModel>> getReportReasons() async {
    getReportReasonsCalls++;
    if (reasonsShouldFail) {
      return Left(ServerFailure('reasons failed'));
    }
    return Right(ReportModel.fromJson(Map<String, dynamic>.from(_reasonsJson)));
  }

  @override
  Future<Either<Failure, GeneralModel>> reportAd({
    required int sellerId,
    required int productId,
    required String reason,
    required String description,
  }) async {
    reportAdCalls++;
    lastReportReason = reason;
    lastReportDescription = description;
    if (reportAdShouldFail) {
      return Left(ServerFailure('report failed'));
    }
    return Right(GeneralModel(status: true, message: 'تم إرسال البلاغ'));
  }
}

Widget _harness({
  required Widget child,
  List<BlocProvider> providers = const [],
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => EasyLocalization(
      startLocale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/lang',
      fallbackLocale: const Locale('en'),
      assetLoader: const CodegenLoader(),
      child: Builder(
        builder: (context) => MultiBlocProvider(
          providers: [...providers],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(body: child),
          ),
        ),
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('ReportProduct models', () {
    test('complaints types parse with coercion and skip garbage entries', () {
      final model = ReportProductComplaintsTypesModel.fromJson(_complaintsJson);
      expect(model.status, isTrue);
      final complaints = model.data!.complaints!;
      expect(complaints.length, 3);
      expect(complaints[0].id, 1);
      expect(complaints[0].text, 'احتيال ونصب');
      expect(complaints[2].id, 3);
    });

    test('non-map data payload is dropped, not thrown', () {
      final model = ReportProductComplaintsTypesModel.fromJson({
        'status': '1',
        'data': 'nope',
      });
      expect(model.status, isTrue);
      expect(model.data, isNull);
    });

    test('reasons model coerces ids to strings', () {
      final model = ReportModel.fromJson({
        'status': '1',
        'data': {
          'reasons': [
            {'id': 41, 'name': 'احتيال'},
            'garbage',
          ],
        },
      });
      expect(model.status, isTrue);
      expect(model.data!.reasons!.single.id, '41');
      expect(model.data!.reasons!.single.name, 'احتيال');
    });

    test('add-complaint envelope coerces scalars', () {
      final model = AddComplaintModel.fromJson({
        'status': '1',
        'number': '9',
        'message': 'ok',
      });
      expect(model.status, isTrue);
      expect(model.number, 9);
      expect(model.message, 'ok');
    });
  });

  group('ReportReason mapping', () {
    test('complaints map to string ids and drop id-less rows', () {
      final reasons = ReportReason.fromComplaintsModel(
        ReportProductComplaintsTypesModel.fromJson({
          'data': {
            'complaints': [
              {'id': 1, 'text': 'a'},
              {'text': 'no id'},
            ],
          },
        }),
      );
      expect(reasons.map((r) => r.id), ['1']);
      expect(reasons.single.label, 'a');
    });

    test('ad reasons fall back to the id as label', () {
      final reasons = ReportReason.fromReportModel(
        ReportModel.fromJson({
          'data': {
            'reasons': [
              {'id': 'r1'},
              {'id': '', 'name': 'empty id'},
            ],
          },
        }),
      );
      expect(reasons.single.id, 'r1');
      expect(reasons.single.label, 'r1');
    });
  });

  group('ReportProductCubit', () {
    test('initial state', () {
      final cubit = ReportProductCubit(FakeReportProductsRepos());
      expect(cubit.state, isA<ReportProductInitialState>());
      expect(cubit.reasonsFor(ReportFlow.ad), isEmpty);
      expect(cubit.reasonsFor(ReportFlow.complaint), isEmpty);
      cubit.close();
    });

    test('complaint reasons load and a refetch replaces the list', () async {
      final repo = FakeReportProductsRepos();
      final cubit = ReportProductCubit(repo);
      final events = <ReportProductStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.getReasons(ReportFlow.complaint);
      await Future<void>.delayed(Duration.zero);
      expect(repo.getComplaintsTypesCalls, 1);
      expect(cubit.reasonsFor(ReportFlow.complaint).length, 3);
      expect(events.first, isA<ReportReasonsLoadingState>());
      expect(events.last, isA<ReportReasonsSuccessState>());
      await sub.cancel();

      await cubit.getReasons(ReportFlow.complaint);
      expect(cubit.reasonsFor(ReportFlow.complaint).length, 3);
      await cubit.close();
    });

    test('a failure emits an error state for that flow', () async {
      final repo = FakeReportProductsRepos()..complaintsShouldFail = true;
      final cubit = ReportProductCubit(repo);
      final events = <ReportProductStates>[];
      final sub = cubit.stream.listen(events.add);

      await cubit.getReasons(ReportFlow.complaint);
      await Future<void>.delayed(Duration.zero);

      final error = events.last as ReportReasonsErrorState;
      expect(error.flow, ReportFlow.complaint);
      expect(error.error, 'fetch failed');
      expect(cubit.reasonsFor(ReportFlow.complaint), isEmpty);
      expect(cubit.isLoading(ReportFlow.complaint), isFalse);
      await sub.cancel();
      await cubit.close();
    });

    test(
      'loadIfNeeded fetches once; refreshLoaded refetches loaded flows',
      () async {
        final repo = FakeReportProductsRepos();
        final cubit = ReportProductCubit(repo);

        cubit.loadIfNeeded(ReportFlow.ad);
        cubit.loadIfNeeded(ReportFlow.ad); // still loading → ignored
        await Future<void>.delayed(Duration.zero);
        cubit.loadIfNeeded(ReportFlow.ad); // loaded → ignored
        expect(repo.getReportReasonsCalls, 1);
        expect(cubit.reasonsFor(ReportFlow.ad).length, 2);

        cubit.refreshLoaded();
        await Future<void>.delayed(Duration.zero);
        expect(repo.getReportReasonsCalls, 2);
        expect(repo.getComplaintsTypesCalls, 0);
        await cubit.close();
      },
    );
  });

  group('ReportFormCubit', () {
    test('flow follows the ids', () {
      final repo = FakeReportProductsRepos();
      expect(
        ReportFormCubit(repo, sellerId: 7, productId: 11).flow,
        ReportFlow.ad,
      );
      expect(ReportFormCubit(repo, sellerId: 7).flow, ReportFlow.complaint);
      expect(ReportFormCubit(repo).flow, ReportFlow.complaint);
    });

    test(
      'submit without a reason emits MissingReason and sends nothing',
      () async {
        final repo = FakeReportProductsRepos();
        final cubit = ReportFormCubit(repo, sellerId: 7, productId: 11);
        final events = <ReportFormStates>[];
        final sub = cubit.stream.listen(events.add);

        await cubit.submit();
        await Future<void>.delayed(Duration.zero);

        expect(events.single, isA<ReportFormMissingReasonState>());
        expect(repo.reportAdCalls, 0);
        await sub.cancel();
        await cubit.close();
      },
    );

    test(
      'ad report sends reason + trimmed notes and clears the form',
      () async {
        final repo = FakeReportProductsRepos();
        final cubit = ReportFormCubit(repo, sellerId: 7, productId: 11);
        final events = <ReportFormStates>[];
        final sub = cubit.stream.listen(events.add);

        cubit.selectReason('r1');
        cubit.notesController.text = ' احتيال واضح ';
        await cubit.submit();
        await Future<void>.delayed(Duration.zero);

        expect(repo.reportAdCalls, 1);
        expect(repo.lastReportReason, 'r1');
        expect(repo.lastReportDescription, 'احتيال واضح');
        expect(events.last, isA<ReportFormSuccessState>());
        expect(cubit.selectedReasonId, isNull);
        expect(cubit.notesController.text, isEmpty);
        await sub.cancel();
        await cubit.close();
      },
    );

    test('complaint sends the int id; a failure keeps the form', () async {
      final repo = FakeReportProductsRepos();
      final cubit = ReportFormCubit(repo);
      cubit.selectReason('3');
      await cubit.submit();
      expect(repo.addComplaintCalls, 1);
      expect(repo.lastComplaintId, 3);
      expect(cubit.state, isA<ReportFormSuccessState>());
      await cubit.close();

      final failRepo = FakeReportProductsRepos()..addComplaintShouldFail = true;
      final failCubit = ReportFormCubit(failRepo);
      failCubit.selectReason('1');
      await failCubit.submit();
      expect((failCubit.state as ReportFormErrorState).error, 'submit failed');
      expect(failCubit.selectedReasonId, '1');
      await failCubit.close();
    });
  });

  group('Report widgets', () {
    void tallView(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('complaint body loads reasons and submits the selection', (
      tester,
    ) async {
      tallView(tester);
      final repo = FakeReportProductsRepos();
      final cubit = ReportProductCubit(repo);

      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<ReportProductCubit>.value(value: cubit)],
          child: const ReportProductViewBody(),
        ),
      );
      await _settle(tester);

      expect(repo.getComplaintsTypesCalls, 1);
      expect(find.text('احتيال ونصب'), findsOneWidget);
      expect(find.text('إعلان مضلل'), findsOneWidget);

      // Send without selecting anything — nothing is submitted.
      await tester.tap(find.text('ارسال'));
      await _settle(tester);
      expect(repo.addComplaintCalls, 0);

      await tester.tap(find.text('محتوى غير لائق'));
      await _settle(tester);
      await tester.tap(find.text('ارسال'));
      await _settle(tester);
      expect(repo.addComplaintCalls, 1);
      expect(repo.lastComplaintId, 2);
    });

    testWidgets('ad body loads reasons, selects one and submits', (
      tester,
    ) async {
      tallView(tester);
      final repo = FakeReportProductsRepos();
      final cubit = ReportProductCubit(repo);

      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<ReportProductCubit>.value(value: cubit)],
          child: const ReportProductViewBody(sellerId: 7, productId: 11),
        ),
      );
      await _settle(tester);

      expect(repo.getReportReasonsCalls, 1);
      expect(repo.getComplaintsTypesCalls, 0);
      expect(find.text('احتيال'), findsOneWidget);

      await tester.tap(find.text('ارسال'));
      await _settle(tester);
      expect(repo.reportAdCalls, 0);

      await tester.tap(find.text('احتيال'));
      await _settle(tester);
      await tester.tap(find.text('ارسال'));
      await _settle(tester);
      expect(repo.reportAdCalls, 1);
      expect(repo.lastReportReason, 'r1');
    });

    testWidgets('reasons error shows retry that refetches', (tester) async {
      tallView(tester);
      final repo = FakeReportProductsRepos()..reasonsShouldFail = true;
      final cubit = ReportProductCubit(repo);

      await tester.pumpWidget(
        _harness(
          providers: [BlocProvider<ReportProductCubit>.value(value: cubit)],
          child: const ReportProductViewBody(sellerId: 7, productId: 11),
        ),
      );
      await _settle(tester);
      expect(repo.getReportReasonsCalls, 1);
      expect(find.text('احتيال'), findsNothing);

      repo.reasonsShouldFail = false;
      await cubit.getReasons(ReportFlow.ad);
      await _settle(tester);
      expect(find.text('احتيال'), findsOneWidget);
    });
  });
}
