import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/general_models/json_value.dart';
import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/features/allCategories/data/models/all_categories_model.dart'
    as cats;
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_cubit.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_states.dart';
import 'package:by3ly/features/allSubCategories/data/models/all_sub_categories_model.dart'
    as subs;
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/products_filter.dart';
import 'products_filter_widgets/filter_apply_button.dart';
import 'products_filter_widgets/filter_category_fields.dart';
import 'products_filter_widgets/filter_choice_section.dart';
import 'products_filter_widgets/filter_place_fields.dart';
import 'products_filter_widgets/filter_price_fields.dart';
import 'products_filter_widgets/filter_section_card.dart';
import 'products_filter_widgets/filter_sheet_header.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/allSubCategories/data/repos/all_sub_categories_repo.dart';

/// Opens the shared products filter bottom sheet and returns the
/// filter picked by the user (or null if dismissed).
///
/// Categories / sub-categories are provided through their cubits so the
/// API is hit only once per session (static cache) no matter how many
/// times the sheet opens.
Future<ProductsFilter?> showProductsFilterSheet({
  required BuildContext context,
  required ProductsFilter initial,
  List<String> availableTypes = const [],
  bool categoryAndPlaceOnly = false,
}) {
  return showModalBottomSheet<ProductsFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surfaceVariant,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return MultiBlocProvider(
        providers: [
          // No auto-fetch here: the sheet's initState drives the single
          // fetch (avoids two parallel network calls on open).
          BlocProvider(
            create: (_) => AllCategoriesCubit(getIt.get<AllCategoriesRepo>()),
          ),
          BlocProvider(
            create: (_) =>
                AllSubCategoriesCubit(getIt.get<AllSubCategoriesRepo>()),
          ),
        ],
        // Fixed height (80% of the screen) so the sheet never jumps while
        // dropdowns load; content is compacted to fit it.
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.8,
          child: ProductsFilterSheet(
            initial: initial,
            availableTypes: availableTypes,
            categoryAndPlaceOnly: categoryAndPlaceOnly,
          ),
        ),
      );
    },
  );
}

/// Bottom sheet to pick category, type, price range, place, shipping and
/// condition. Pops with the new [ProductsFilter], `ProductsFilter.empty()`
/// on "clear all", or nothing when nothing was picked.
class ProductsFilterSheet extends StatefulWidget {
  const ProductsFilterSheet({
    super.key,
    required this.initial,
    required this.availableTypes,
    this.categoryAndPlaceOnly = false,
  });

  final ProductsFilter initial;
  final List<String> availableTypes;

  /// Hides price, shipping and condition, which wanted requests don't have.
  final bool categoryAndPlaceOnly;

  @override
  State<ProductsFilterSheet> createState() => _ProductsFilterSheetState();
}

class _ProductsFilterSheetState extends State<ProductsFilterSheet> {
  String? _type;
  int? _cityId;
  int? _centerId;
  int? _categoryId;
  int? _subCategoryId;
  String? _shippingType; // null = both
  String? _condition; // null = both
  late final TextEditingController _minController;
  late final TextEditingController _maxController;

  List<cats.MainCategory> _categories = const [];
  List<subs.SubCategory> _subCategories = const [];
  bool _loadingCats = false;
  bool _loadingSubs = false;
  String? _catsError;
  int _rejectVersion = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _type = initial.type;
    _cityId = initial.cityId;
    _centerId = initial.centerId;
    _categoryId = initial.categoryId;
    _subCategoryId = initial.subCategoryId;
    _shippingType = initial.shippingType;
    _condition = initial.condition;
    _minController = TextEditingController(
      text: initial.minPrice?.toStringAsFixed(0) ?? '',
    );
    _maxController = TextEditingController(
      text: initial.maxPrice?.toStringAsFixed(0) ?? '',
    );
    if (_cityId == null) _preselectUserPlace();
    // If the shared cities list hasn't loaded yet (slow network on app
    // start), fetch it now so the dropdowns appear without reopening.
    final locationCubit = context.read<ChooseLocationCubit>();
    if (locationCubit.cities.isEmpty) {
      locationCubit.loadCities();
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  /// Default place = the user's own (changeable), when the incoming filter
  /// has none. Guests have no [ProfileCubit] above the sheet.
  void _preselectUserPlace() {
    try {
      final user = context.read<ProfileCubit>().user;
      final profileCityId = jsonInt(user?.cityId);
      if (profileCityId == null) return;
      _cityId = profileCityId;
      _centerId ??= jsonInt(user?.centerId);
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Categories

  /// Clears a preselected category that is locked or no longer listed.
  void _setCategories(List<cats.MainCategory> list, {String? error}) {
    final preselected = list.firstWhere(
      (c) => c.id == _categoryId,
      orElse: () => const cats.MainCategory(),
    );
    setState(() {
      _loadingCats = false;
      _categories = list;
      _catsError = error;
      if (!preselected.isAvailable) {
        _categoryId = null;
        _subCategoryId = null;
      }
    });
    if (_categoryId != null) _loadSubCategories(_categoryId!);
  }

  Future<void> _loadCategories() async {
    // Session cache first: no network call on reopen.
    final cached = AllCategoriesCubit.cachedCategories ?? const [];
    if (cached.isNotEmpty) return _setCategories(cached);

    setState(() {
      _loadingCats = true;
      _catsError = null;
    });
    // Goes through the cubit so the result fills the session cache.
    final cubit = context.read<AllCategoriesCubit>();
    try {
      await cubit.getAllCategories();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingCats = false;
        _catsError = handleError(e).errMessage;
      });
      return;
    }
    if (!mounted) return;
    final list = cubit.categories;
    final state = cubit.state;
    _setCategories(
      list,
      error: list.isEmpty && state is GetAllCategoriesError
          ? state.message
          : null,
    );
  }

  Future<void> _loadSubCategories(int categoryId) async {
    // Session cache first: no network call on reopen.
    final cached = AllSubCategoriesCubit.cachedFor(categoryId) ?? const [];
    if (cached.isNotEmpty) {
      if (!mounted || _categoryId != categoryId) return;
      setState(() {
        _loadingSubs = false;
        _subCategories = cached;
      });
      return;
    }
    setState(() {
      _loadingSubs = true;
      _subCategories = const [];
    });
    // Goes through the cubit so the result fills the session cache.
    final cubit = context.read<AllSubCategoriesCubit>();
    var loaded = true;
    try {
      await cubit.getAllSubCategories(categoryId: categoryId);
    } catch (_) {
      loaded = false;
    }
    // The user may have picked another category while loading:
    // ignore stale responses.
    if (!mounted || _categoryId != categoryId) return;
    setState(() {
      _loadingSubs = false;
      if (loaded) _subCategories = cubit.subCategories;
    });
  }

  Future<void> _onCategoryChanged(int? value) async {
    if (value != null) {
      final selected = _categories.firstWhere(
        (c) => c.id == value,
        orElse: () => const cats.MainCategory(),
      );
      if (!selected.isAvailable) {
        await showCategoryUnavailableDialog(context);
        if (!mounted) return;
        // Rebuild the field so the rejected value does not stay selected.
        setState(() => _rejectVersion++);
        return;
      }
    }
    setState(() {
      _categoryId = value;
      // Reset the dependent sub-category when the category changes.
      _subCategoryId = null;
      _subCategories = const [];
    });
    if (value != null) _loadSubCategories(value);
  }

  // ---------------------------------------------------------------------------
  // Result

  /// Live count of what the user picked in this sheet opening.
  int get _activeCount =>
      (_categoryId != null ? 1 : 0) +
      (_subCategoryId != null ? 1 : 0) +
      (_type != null ? 1 : 0) +
      (_minController.text.trim().isNotEmpty ? 1 : 0) +
      (_maxController.text.trim().isNotEmpty ? 1 : 0) +
      (_cityId != null ? 1 : 0) +
      (_shippingType != null ? 1 : 0) +
      (_condition != null ? 1 : 0);

  bool get _hasSelection => _activeCount > 0 || _centerId != null;

  /// Closes the sheet and resets any active filter.
  void _clearAll() => Navigator.pop(context, const ProductsFilter.empty());

  void _apply() {
    final initial = widget.initial;
    String? cityName;
    String? centerName;
    for (final city in context.read<ChooseLocationCubit>().cities) {
      if (city.id != _cityId) continue;
      cityName = city.name;
      for (final center in city.centers) {
        if (center.id == _centerId) centerName = center.name;
      }
      break;
    }
    // Fall back to the initial names when the lists haven't loaded
    // (e.g. reopening the sheet offline with an active filter).
    final categoryName =
        _nameOf(_categories, _categoryId, (c) => c.id, (c) => c.name) ??
        (initial.categoryId == _categoryId ? initial.categoryName : null);
    final subCategoryName =
        _nameOf(_subCategories, _subCategoryId, (s) => s.id, (s) => s.name) ??
        (initial.subCategoryId == _subCategoryId
            ? initial.subCategoryName
            : null);

    final filter = ProductsFilter(
      type: _type,
      minPrice: double.tryParse(_minController.text.trim()),
      maxPrice: double.tryParse(_maxController.text.trim()),
      cityId: _cityId,
      cityName: cityName ?? initial.cityName,
      centerId: _centerId,
      centerName: centerName ?? initial.centerName,
      categoryId: _categoryId,
      categoryName: categoryName,
      subCategoryId: _subCategoryId,
      subCategoryName: subCategoryName,
      shippingType: _shippingType,
      condition: _condition,
    );
    // Nothing selected: just close, don't fire any filter call.
    final nothingPicked = filter.isEmpty && _centerId == null;
    Navigator.pop(context, nothingPicked ? null : filter);
  }

  static String? _nameOf<T>(
    List<T> items,
    int? id,
    int? Function(T) idOf,
    String? Function(T) nameOf,
  ) {
    if (id == null) return null;
    for (final item in items) {
      if (idOf(item) == id) return nameOf(item);
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // UI

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 8);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterSheetHeader(
                activeCount: _activeCount,
                onClearAll: _hasSelection ? _clearAll : null,
              ),
              const SizedBox(height: 10),
              FilterSectionCard(
                icon: Icons.grid_view_rounded,
                title: context.tr(LocaleKeys.chooseCategory),
                child: FilterCategoryFields(
                  categories: _categories,
                  loadingCategories: _loadingCats,
                  categoriesError: _catsError,
                  onRetryCategories: _loadCategories,
                  categoryId: _categoryId,
                  onCategoryChanged: _onCategoryChanged,
                  subCategories: _subCategories,
                  loadingSubCategories: _loadingSubs,
                  subCategoryId: _subCategoryId,
                  onSubCategoryChanged: (value) =>
                      setState(() => _subCategoryId = value),
                  rejectVersion: _rejectVersion,
                ),
              ),
              gap,
              if (widget.availableTypes.isNotEmpty) ...[
                FilterChoiceSection<String>(
                  icon: Icons.sell_outlined,
                  title: context.tr(LocaleKeys.type),
                  choices: [
                    for (final t in widget.availableTypes)
                      (value: t, label: t, icon: null),
                  ],
                  selected: _type,
                  onSelected: (value) => setState(() => _type = value),
                ),
                gap,
              ],
              if (!widget.categoryAndPlaceOnly) ...[
                FilterSectionCard(
                  icon: Icons.payments_outlined,
                  title: context.tr(LocaleKeys.price),
                  child: FilterPriceFields(
                    minController: _minController,
                    maxController: _maxController,
                    onChanged: () => setState(() {}),
                  ),
                ),
                gap,
              ],
              FilterSectionCard(
                icon: Icons.location_on_outlined,
                title: context.tr(LocaleKeys.place),
                child: FilterPlaceFields(
                  cityId: _cityId,
                  centerId: _centerId,
                  onCityChanged: (value) => setState(() {
                    _cityId = value;
                    // Reset the center when the city changes.
                    _centerId = null;
                  }),
                  onCenterChanged: (value) => setState(() => _centerId = value),
                ),
              ),
              gap,
              if (!widget.categoryAndPlaceOnly) ...[
                FilterChoiceSection<String>(
                  icon: Icons.local_shipping_outlined,
                  title: context.tr(LocaleKeys.chooseShippingType),
                  allIcon: Icons.apps_rounded,
                  choices: [
                    (
                      value: 'free',
                      label: context.tr(LocaleKeys.freeShipping),
                      icon: Icons.local_shipping_outlined,
                    ),
                    (
                      value: 'paid',
                      label: context.tr(LocaleKeys.paidShipping),
                      icon: Icons.payments_outlined,
                    ),
                  ],
                  selected: _shippingType,
                  onSelected: (value) => setState(() => _shippingType = value),
                ),
                gap,
                FilterChoiceSection<String>(
                  icon: Icons.verified_outlined,
                  title: context.tr(LocaleKeys.chooseProductStatus),
                  allIcon: Icons.apps_rounded,
                  choices: [
                    (
                      value: 'new',
                      label: context.tr(LocaleKeys.conditionNew),
                      icon: Icons.fiber_new_rounded,
                    ),
                    (
                      value: 'used',
                      label: context.tr(LocaleKeys.conditionUsed),
                      icon: Icons.history_rounded,
                    ),
                  ],
                  selected: _condition,
                  onSelected: (value) => setState(() => _condition = value),
                ),
              ],
              const SizedBox(height: 10),
              FilterApplyButton(activeCount: _activeCount, onPressed: _apply),
              gap,
            ],
          ),
        ),
      ),
    );
  }
}
