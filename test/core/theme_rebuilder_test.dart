import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/theme_rebuilder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reads the static palette only, like most of the app's widgets.
class _PaletteLabel extends StatelessWidget {
  const _PaletteLabel();

  @override
  Widget build(BuildContext context) =>
      Text(AppColors.isDark ? 'dark' : 'light');
}

Widget _app(bool dark) {
  AppColors.isDark = dark; // What AppThemes.sync does in my_app.dart.
  return MaterialApp(
    theme: dark ? ThemeData.dark() : ThemeData.light(),
    builder: (context, child) => ThemeRebuilder(child: child!),
    home: const Scaffold(body: _PaletteLabel()),
  );
}

void main() {
  tearDown(() => AppColors.isDark = false);

  testWidgets('widgets reading AppColors follow a theme switch', (
    tester,
  ) async {
    await tester.pumpWidget(_app(false));
    expect(find.text('light'), findsOneWidget);

    await tester.pumpWidget(_app(true));
    await tester.pumpAndSettle();
    expect(find.text('dark'), findsOneWidget);

    await tester.pumpWidget(_app(false));
    await tester.pumpAndSettle();
    expect(find.text('light'), findsOneWidget);
  });
}
