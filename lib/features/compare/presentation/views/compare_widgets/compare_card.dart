import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Rounded white card with a hairline border, shared by the comparison
/// table sections.
class CompareCard extends StatelessWidget {
  const CompareCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border),
      ),
      child: child,
    );
  }
}

/// Lays [values] out side by side, split by thin vertical dividers.
/// A single value takes the full width.
class CompareValuesRow extends StatelessWidget {
  const CompareValuesRow({
    super.key,
    required this.values,
    required this.builder,
    this.dividerHeight,
    this.dividerSpacing = 0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final List<String> values;
  final Widget Function(String value) builder;

  /// Null stretches the divider to the row's height.
  final double? dividerHeight;

  /// Horizontal gap on each side of a divider.
  final double dividerSpacing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    if (values.length == 1) {
      return SizedBox(width: double.infinity, child: builder(values.single));
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          for (int i = 0; i < values.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: dividerHeight,
                margin: EdgeInsets.symmetric(horizontal: dividerSpacing),
                color: context.colors.border,
              ),
            Expanded(child: builder(values[i])),
          ],
        ],
      ),
    );
  }
}
