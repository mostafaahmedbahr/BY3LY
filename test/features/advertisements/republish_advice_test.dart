import 'package:by3ly/features/addAdvertisements/presentation/view_model/ad_form_step.dart';
import 'package:by3ly/features/advertisements/data/models/republish_advice_model.dart';
import 'package:by3ly/features/advertisements/presentation/views/advertisements_widgets/republish_advice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/helpers/core_test_harness.dart';

Map<String, dynamic> _json({bool available = true}) => {
  'status': true,
  'message': 'ok',
  'data': {
    'ad_id': 15,
    'context': 'republish',
    'should_show': true,
    'headline': 'إعلانك جاب مشاهدات أقل من أغلب إعلانات نفس القسم',
    'comparison': {
      'available': available,
      'scope_name': 'أندرويد',
      'your_views': available ? 100 : null,
      'peer_median_views': available ? 400 : null,
      'peer_top_views': available ? 1000 : null,
    },
    'tips': [
      for (final (code, action) in [
        ('views_low', 'edit_ad'),
        ('price_high', 'edit_price'),
        ('few_images', 'edit_images'),
      ])
        {
          'code': code,
          'title': 'title $code',
          'body': 'في أندرويد متوسط المشاهدات 400، وأعلى إعلان وصل 1000. ' * 2,
          'action': action,
        },
    ],
    'actions': {
      'can_edit': true,
      'can_continue': true,
      'continue_endpoint': 'republishAd',
    },
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  test('parses the documented response', () {
    final advice = RepublishAdviceModel.fromJson(_json()).data!;
    expect(advice.shouldShow, isTrue);
    expect(advice.continueEndpoint, 'republishAd');
    expect(advice.comparison?.medianViews, 400);
    expect(advice.tips, hasLength(3));
  });

  test('a small sample has no comparison', () {
    final advice = RepublishAdviceModel.fromJson(_json(available: false)).data!;
    expect(advice.comparison, isNull);
  });

  test('tip actions open the matching form step', () {
    expect(adviceEditStep('edit_price'), AdFormStep.price);
    expect(adviceEditStep('edit_images'), AdFormStep.images);
    expect(adviceEditStep('edit_description'), AdFormStep.details);
    expect(adviceEditStep('edit_ad'), AdFormStep.category);
    expect(adviceEditStep(null), AdFormStep.category);
  });

  for (final (:locale, :dark) in kLocaleThemeMatrix) {
    testWidgets('sheet returns the choice ${describeVariant(locale, dark)}', (
      tester,
    ) async {
      RepublishChoice? choice;
      await pumpCoreWidget(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => choice = await showRepublishAdviceSheet(
              context,
              advice: RepublishAdviceModel.fromJson(_json()).data!,
              republish: true,
            ),
            child: const Text('open'),
          ),
        ),
        locale: locale,
        dark: dark,
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('400'), findsOneWidget);
      await tester.tap(find.text('title price_high'));
      await tester.pumpAndSettle();
      expect(choice?.editStep, AdFormStep.price);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final buttons = find.byType(ElevatedButton);
      await tester.ensureVisible(buttons.last);
      await tester.pumpAndSettle();
      await tester.tap(buttons.last);
      await tester.pumpAndSettle();
      expect(choice, isNotNull);
      expect(choice!.editStep, isNull);
    });
  }
}
