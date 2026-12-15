/// One row of the comparison table: a label and one value per product,
/// with `-` standing for a missing value.
class SpecRowData {
  const SpecRowData({
    required this.label,
    required this.values,
    this.highlight = false,
    this.strikethrough = false,
  });

  final String label;
  final List<String> values;
  final bool highlight;
  final bool strikethrough;
}
