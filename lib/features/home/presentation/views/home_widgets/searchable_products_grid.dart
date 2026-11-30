import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/search_filter_cache.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Shared "see all" surface: local search box + lazy product grid.
/// Mirrors the most-viewed screen; each section only supplies its items,
/// its card builder and the fields that should be searchable.
class SearchableProductsGrid<T> extends StatefulWidget {
  const SearchableProductsGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.searchableText,
    this.padding = const EdgeInsets.all(20),
  });

  final List<T> items;
  final Widget Function(T item) itemBuilder;

  /// Lower-cased here or in the widget — comparison is case-insensitive.
  final List<String> Function(T item) searchableText;
  final EdgeInsetsGeometry padding;

  @override
  State<SearchableProductsGrid<T>> createState() =>
      _SearchableProductsGridState<T>();
}

class _SearchableProductsGridState<T> extends State<SearchableProductsGrid<T>> {
  final TextEditingController _searchController = TextEditingController();
  final SearchDebouncer _debounce = SearchDebouncer();
  final FilteredListCache<T> _filteredCache = FilteredListCache<T>();

  @override
  void dispose() {
    _debounce.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<T> _filtered() {
    final query = _searchController.text.trim().toLowerCase();
    final key = '$query|${FilteredListCache.sourceKey(widget.items)}';
    return _filteredCache.get(key, () {
      if (query.isEmpty) return widget.items;
      return widget.items.where((item) {
        return widget
            .searchableText(item)
            .any((field) => field.toLowerCase().contains(query));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = _filtered();
    return Padding(
      padding: widget.padding,
      child: Column(
        children: [
          CustomTextFormField(
            controller: _searchController,
            keyboardType: TextInputType.text,
            hintText: context.tr(LocaleKeys.searchWithBy3ly),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SvgPicture.asset(AppImages.search),
            ),
            suffixIcon: _searchController.text.trim().isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      _debounce.cancel();
                      setState(() => _searchController.clear());
                    },
                  )
                : null,
            onChanged: (_) => _debounce(() => setState(() {})),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 56,
                          color: AppColors.border,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchController.text.trim().isNotEmpty
                              ? context.tr(LocaleKeys.noResults)
                              : context.tr(LocaleKeys.noProductsInSection),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 235,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) =>
                        widget.itemBuilder(products[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
