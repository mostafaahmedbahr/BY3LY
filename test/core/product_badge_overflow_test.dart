import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a badge in a narrow slot does not overflow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 60,
            child: Wrap(
              children: [
                ProductBadge(
                  label: 'A very long featured label',
                  icon: Icons.auto_awesome_rounded,
                  color: Colors.amber,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
