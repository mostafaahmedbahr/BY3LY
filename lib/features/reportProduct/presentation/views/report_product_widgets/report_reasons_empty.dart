import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Shown when the server sent no reasons.
class ReportReasonsEmpty extends StatelessWidget {
  const ReportReasonsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Icon(
          Icons.flag_outlined,
          size: 48,
          color: context.colors.border,
        ),
      ),
    );
  }
}
