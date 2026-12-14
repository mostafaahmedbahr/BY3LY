import 'package:by3ly/core/utils/search_filter_cache.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_widgets/products_filter.dart';

import '../../data/models/all_products_search_model.dart';

/// Filters the loaded products by the typed query and, as a local fallback
/// for pages loaded before a filter change, by the [ProductsFilter].
///
/// The last result is cached, so rebuilds that change nothing are free.
class SearchProductsMatcher {
  final _cache = FilteredListCache<Products>();

  List<Products> match(
    List<Products> source, {
    required String query,
    required ProductsFilter filter,
  }) {
    final q = query.trim().toLowerCase();
    final key =
        '$q|${filter.type}|${filter.toQueryParams()}|'
        '${FilteredListCache.sourceKey(source)}';
    return _cache.get(
      key,
      () => source
          .where((p) => _matchesQuery(p, q) && _matchesFilter(p, filter))
          .toList(),
    );
  }

  bool _matchesQuery(Products p, String q) {
    if (q.isEmpty) return true;
    return (p.name ?? '').toLowerCase().contains(q) ||
        (p.desc ?? '').toLowerCase().contains(q);
  }

  bool _matchesFilter(Products p, ProductsFilter f) {
    return _matchesType(p, f) &&
        _matchesCategory(p, f) &&
        _matchesOption(p.shippingType, f.shippingType) &&
        _matchesOption(p.condition, f.condition) &&
        _matchesPrice(p, f) &&
        _matchesPlace(p, f);
  }

  bool _matchesType(Products p, ProductsFilter f) =>
      f.type == null || (p.type ?? '').trim() == f.type;

  bool _matchesCategory(Products p, ProductsFilter f) {
    if (f.categoryId != null && !_sameId(p.categoryId, f.categoryId!)) {
      return false;
    }
    if (f.subCategoryId != null &&
        !_sameId(p.subCategoryId, f.subCategoryId!)) {
      return false;
    }
    return true;
  }

  /// `both` / null means "no filter"; products with no value are kept.
  bool _matchesOption(String? value, String? wanted) {
    if (wanted == null || wanted == 'both') return true;
    final v = (value ?? '').trim().toLowerCase();
    return v.isEmpty || v == wanted;
  }

  bool _matchesPrice(Products p, ProductsFilter f) {
    if (f.minPrice == null && f.maxPrice == null) return true;
    final price = _parsePrice(p.price);
    if (price == null) return false;
    if (f.minPrice != null && price < f.minPrice!) return false;
    if (f.maxPrice != null && price > f.maxPrice!) return false;
    return true;
  }

  bool _matchesPlace(Products p, ProductsFilter f) {
    if (f.cityId == null) return true;
    final location = p.location?.toString() ?? '';
    bool inLocation(String? name) => name != null && location.contains(name);

    final cityOk = _sameId(p.cityId, f.cityId!) || inLocation(f.cityName);
    if (!cityOk) return false;
    if (f.centerId != null) {
      return _sameId(p.centerId, f.centerId!) || inLocation(f.centerName);
    }
    return f.centerName == null || inLocation(f.centerName);
  }

  double? _parsePrice(String? price) {
    final raw = (price ?? '').replaceAll(RegExp(r'[^0-9.]'), '');
    return raw.isEmpty ? null : double.tryParse(raw);
  }

  /// The API sends ids as int, double or string.
  bool _sameId(dynamic value, int id) => switch (value) {
    int v => v == id,
    double v => v.toInt() == id,
    String v => int.tryParse(v.trim()) == id,
    _ => false,
  };
}
