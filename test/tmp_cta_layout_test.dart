import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_widgets/premium_cta_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> dump(
    WidgetTester tester,
    TextDirection dir,
    IconData icon,
    String name,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: dir,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 350,
                child: PremiumCtaButton(
                  submitting: false,
                  label: 'Next',
                  icon: icon,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final textRect = tester.getRect(find.text('Next'));
    final iconRect = tester.getRect(find.byType(Icon));
    // ignore: avoid_print
    print(
      '$name: text=$textRect icon=$iconRect '
      'iconLeftOfText=${iconRect.left < textRect.left}',
    );
  }

  testWidgets('cta layout both directions', (tester) async {
    await dump(tester, TextDirection.ltr, Icons.arrow_forward_ios_rounded, 'LTR arrow_forward');
    await dump(tester, TextDirection.rtl, Icons.arrow_back_ios_new_rounded, 'RTL arrow_back');
  });
}
