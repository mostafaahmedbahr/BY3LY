import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/features/howToMakePurchase/data/models/how_to_make_purchase_model.dart';
import 'package:by3ly/features/howToMakePurchase/data/repos/how_to_make_purchase_repo_impl.dart';
import 'package:by3ly/features/howToMakePurchase/presentation/view_model/how_to_make_purchase_cubit.dart';
import 'package:by3ly/features/howToMakePurchase/presentation/view_model/how_to_make_purchase_states.dart';
import 'package:by3ly/features/howToMakePurchase/presentation/view_model/instruction_blocks_parser.dart';
import 'package:by3ly/features/howToMakePurchase/presentation/views/how_to_make_purchase_view.dart';
import 'package:by3ly/lang/codegen_loader.g.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeArticleHowToMakePurchaseRepo implements HowToMakePurchaseRepoImpl {
  @override
  Future<Either<Failure, HowToMakePurchaseModel>> getInstructions() async {
    return Right(
      HowToMakePurchaseModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {
          'id': 1,
          'title': 'كيف تتم عملية الشراء؟',
          'html': '''
<article lang="ar" dir="rtl" style="padding:24px;background:#ffffff;color:#1e293b">
  <header style="padding:24px;background:#eff6ff">
    <h1 style="color:#1d4ed8">كيف تتم عملية الشراء؟</h1>
    <p>مقدمة قصيرة عن الشراء.</p>
  </header>
  <section style="padding:20px;border:1px solid #e2e8f0">
    <h2>١. اختر المنتج المناسب</h2>
    <p>راجع الإعلان قبل الدفع.</p>
    <ul><li>تأكد من حالة المنتج.</li></ul>
  </section>
  <aside style="padding:20px;background:#fffbeb">
    <h2>قبل أن تؤكد الاتفاق</h2>
    <p>حدّد طريقة الدفع.</p>
  </aside>
  <section style="padding:20px;background:#f0fdf4">
    <h2>قائمة مراجعة سريعة</h2>
    <ul><li>راجعت الإعلان.</li></ul>
  </section>
</article>
''',
          'language': 'ar',
          'direction': 'rtl',
          'updated_at': '2026-11-06 10:00:00',
        },
      }),
    );
  }
}

class FakeHowToMakePurchaseRepo implements HowToMakePurchaseRepoImpl {
  FakeHowToMakePurchaseRepo({this.succeed = true, this.message = 'ok'});

  final bool succeed;
  final String message;

  int calls = 0;

  @override
  Future<Either<Failure, HowToMakePurchaseModel>> getInstructions() async {
    calls++;
    if (!succeed) return Left(ServerFailure('offline'));
    return Right(
      HowToMakePurchaseModel.fromJson({
        'status': true,
        'message': message,
        'data': {
          'id': 1,
          'title': 'تعليمات الشراء',
          'html': '<p>خطوة بخطوة</p><ul><li>تواصل مع البائع</li></ul>',
          'language': 'ar',
          'direction': 'rtl',
          'updated_at': '2026-11-06 10:00:00',
        },
      }),
    );
  }
}

Widget _testApp({Widget? child}) {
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
        builder: (context) => MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: child ?? const HowToMakePurchaseView(),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async {
    if (getIt.isRegistered<HowToMakePurchaseRepoImpl>()) {
      await getIt.unregister<HowToMakePurchaseRepoImpl>();
    }
  });

  group('HowToMakePurchaseModel parsing', () {
    test('full envelope parses', () {
      final model = HowToMakePurchaseModel.fromJson({
        'status': true,
        'message': 'ok',
        'data': {'id': 1, 'title': 'تعليمات', 'html': '<p>x</p>'},
      });
      expect(model.status, isTrue);
      expect(model.data?.title, 'تعليمات');
      expect(model.data?.html, '<p>x</p>');
    });

    test('status 1 / "true" parse as true, status 0 as false', () {
      expect(HowToMakePurchaseModel.fromJson({'status': 1}).status, isTrue);
      expect(
        HowToMakePurchaseModel.fromJson({'status': 'true'}).status,
        isTrue,
      );
      expect(HowToMakePurchaseModel.fromJson({'status': 0}).status, isFalse);
    });

    test('non-map data keeps the app alive instead of crashing', () {
      final model = HowToMakePurchaseModel.fromJson({
        'status': true,
        'data': ['unexpected', 'list'],
      });
      expect(model.status, isTrue);
      expect(model.data, isNull);
    });
  });

  group('InstructionBlocksParser', () {
    test('splits an article into hero, numbered steps, note and checklist', () {
      final blocks = InstructionBlocksParser.parse('''
<article>
  <header><h1>Title</h1><p>Intro</p></header>
  <section><h2>١. First</h2><p>a</p></section>
  <section><h2>2) Second</h2><p>b</p></section>
  <aside><h2>Note</h2></aside>
  <section style="background: #F0FDF4"><h2>Check</h2></section>
</article>''', 'Fallback');

      expect(blocks.map((b) => b.type), [
        InstructionBlockType.hero,
        InstructionBlockType.step,
        InstructionBlockType.step,
        InstructionBlockType.note,
        InstructionBlockType.checklist,
      ]);
      expect(blocks.map((b) => b.title), [
        'Title',
        'First',
        'Second',
        'Note',
        'Check',
      ]);
      expect(blocks[2].number, 2);
      expect(blocks[1].bodyHtml, isNot(contains('<h2>')));
    });

    test('plain HTML falls back to one hero with the page title', () {
      final blocks = InstructionBlocksParser.parse('<p>x</p>', ' Page ');
      expect(blocks, hasLength(1));
      expect(blocks.single.type, InstructionBlockType.hero);
      expect(blocks.single.title, 'Page');
      expect(blocks.single.bodyHtml, '<p>x</p>');
    });

    test('adds a hero from the page title when the article has none', () {
      final blocks = InstructionBlocksParser.parse(
        '<article><section><h2>Step</h2></section></article>',
        'Page',
      );
      expect(blocks.first.type, InstructionBlockType.hero);
      expect(blocks.first.title, 'Page');
    });
  });

  group('HowToMakePurchaseCubit', () {
    test('success emits Success with the payload', () async {
      final cubit = HowToMakePurchaseCubit(FakeHowToMakePurchaseRepo());
      await cubit.getInstructions();
      expect(cubit.state, isA<HowToMakePurchaseSuccess>());
      expect(cubit.instructions?.title, 'تعليمات الشراء');
    });

    test('failure emits Error with the failure message', () async {
      final cubit = HowToMakePurchaseCubit(
        FakeHowToMakePurchaseRepo(succeed: false),
      );
      await cubit.getInstructions();
      expect(cubit.state, isA<HowToMakePurchaseError>());
      expect((cubit.state as HowToMakePurchaseError).error, 'offline');
    });
  });

  group('HowToMakePurchaseView', () {
    testWidgets('renders instructions from the server payload', (tester) async {
      final repo = FakeHowToMakePurchaseRepo();
      if (getIt.isRegistered<HowToMakePurchaseRepoImpl>()) {
        await getIt.unregister<HowToMakePurchaseRepoImpl>();
      }
      getIt.registerSingleton<HowToMakePurchaseRepoImpl>(repo);

      await tester.pumpWidget(_testApp());
      // The shimmer never settles — pump manually instead.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('تعليمات الشراء'), findsOneWidget);
      expect(find.text('خطوة بخطوة'), findsOneWidget);
      expect(find.textContaining('تواصل مع الدعم'), findsOneWidget);
      expect(repo.calls, greaterThanOrEqualTo(1));
    });

    testWidgets('splits the article into themed cards without duplicating '
        'the title', (tester) async {
      final repo = FakeArticleHowToMakePurchaseRepo();
      if (getIt.isRegistered<HowToMakePurchaseRepoImpl>()) {
        await getIt.unregister<HowToMakePurchaseRepoImpl>();
      }
      getIt.registerSingleton<HowToMakePurchaseRepoImpl>(repo);

      await tester.pumpWidget(_testApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      // The page title appears once in the app bar and once in the hero — the
      // HTML's own duplicate <h1> has been removed.
      expect(find.text('كيف تتم عملية الشراء؟'), findsNWidgets(2));
      expect(find.text('مقدمة قصيرة عن الشراء.'), findsOneWidget);
      expect(find.text('اختر المنتج المناسب'), findsOneWidget);
      expect(find.text('١. اختر المنتج المناسب'), findsNothing);
      expect(find.text('قبل أن تؤكد الاتفاق'), findsOneWidget);
      expect(find.text('قائمة مراجعة سريعة'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('error payload shows the error widget with a retry', (
      tester,
    ) async {
      final repo = FakeHowToMakePurchaseRepo(succeed: false);
      if (getIt.isRegistered<HowToMakePurchaseRepoImpl>()) {
        await getIt.unregister<HowToMakePurchaseRepoImpl>();
      }
      getIt.registerSingleton<HowToMakePurchaseRepoImpl>(repo);

      await tester.pumpWidget(_testApp());
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('offline'), findsOneWidget);

      await tester.tap(find.text('offline'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(repo.calls, 2);
    });
  });
}
