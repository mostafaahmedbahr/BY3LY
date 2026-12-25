import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../data/models/compare_model.dart';
import 'spec_row_data.dart';

/// The comparison table rows for [products], in display order. A row is
/// left out when no product has a value for it.
List<SpecRowData> buildSpecRows(
  BuildContext context,
  List<CompareProduct> products,
) {
  final rows = <SpecRowData>[];

  void add(
    String labelKey,
    String? Function(CompareProduct p) valueOf, {
    bool highlight = false,
    bool strikethrough = false,
  }) {
    final values = products.map(valueOf).toList(growable: false);
    if (values.every((v) => v == null)) return;
    rows.add(
      SpecRowData(
        label: context.tr(labelKey),
        values: [for (final v in values) v ?? '-'],
        highlight: highlight,
        strikethrough: strikethrough,
      ),
    );
  }

  String? yesNo(bool? value) =>
      value == null ? null : context.tr(value ? LocaleKeys.yes : LocaleKeys.no);

  add(LocaleKeys.price, (p) => p.withCurrency(p.price), highlight: true);
  add(
    LocaleKeys.oldPrice,
    (p) => p.withCurrency(p.oldPrice),
    strikethrough: true,
  );
  add(LocaleKeys.finalPriceLabel, (p) => p.finalPriceText);
  add(LocaleKeys.discountLabel, (p) => p.discountText);
  add(LocaleKeys.type, (p) => p.type);
  add(LocaleKeys.modelLabel, (p) => p.model);
  add(LocaleKeys.markaLabel, (p) => p.marka);
  add(LocaleKeys.place, (p) => p.location);
  add(LocaleKeys.subCategory, (p) => p.subCategory);
  add(LocaleKeys.furnishingLabel, (p) => p.furnishing);
  add(LocaleKeys.rating, (p) => _withCount(p.rate, p.reviewsCount));
  add(LocaleKeys.sellerLabel, (p) => p.seller?.name);
  add(
    LocaleKeys.sellerRatingLabel,
    (p) => _withCount(p.seller?.rating?.toString(), p.seller?.reviewsCount),
  );
  add(LocaleKeys.views, (p) => _positive(p.views));
  add(LocaleKeys.commentsCountLabel, (p) => _positive(p.commentsCount));
  add(LocaleKeys.isNegotiableLabel, (p) => yesNo(p.isNegotiable));
  add(LocaleKeys.urgent, (p) => yesNo(p.isUrgent));
  add(LocaleKeys.dateAdded, (p) => p.date);

  return rows;
}

/// "4 (12)": a rating followed by its review count, when known.
String? _withCount(String? value, int? count) {
  if (value == null) return null;
  return count == null ? value : '$value ($count)';
}

String? _positive(int? value) => value != null && value > 0 ? '$value' : null;

extension on CompareProduct {
  String? withCurrency(String? amount) {
    if (amount == null) return null;
    return currency == null ? amount : '$amount $currency';
  }

  String? get _salePrice => salePriceOf(price, finalPrice, discount);

  /// The price after the discount; null when there is none.
  String? get finalPriceText => withCurrency(_salePrice);

  /// "200 EGP (10%)", isolated so Arabic text does not reorder it.
  String? get discountText {
    final label = discountLabelOf(price, _salePrice, currency: currency);
    return label == null ? null : '\u2066$label\u2069';
  }
}
