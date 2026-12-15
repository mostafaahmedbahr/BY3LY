import 'dart:collection';

import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../data/models/all_sub_categories_model.dart';
import '../../data/repos/all_sub_categories_repo.dart';
import 'all_sub_categories_states.dart';

/// Sub-categories of one main category, shared by the sub-categories screen
/// and the add/edit-ad form (where the category can change several times).
///
/// Results are kept per category in a static session cache, so reopening a
/// category does not call the API again.
class AllSubCategoriesCubit extends Cubit<AllSubCategoriesStates> {
  AllSubCategoriesCubit(this._repo) : super(AllSubCategoriesInitState());

  static AllSubCategoriesCubit get(BuildContext context) =>
      BlocProvider.of<AllSubCategoriesCubit>(context);

  final AllSubCategoriesRepo _repo;

  // ------------------------------------------------------ session cache ---

  static final Map<int, List<SubCategory>> _cache = {};

  /// In-flight requests shared by all instances, one per category: parallel
  /// callers join it instead of firing duplicate network calls.
  static final Map<int, Future<Either<Failure, AllSubCategoriesModel>>>
  _inFlight = {};

  /// Bumped by [clearCache] so a response requested before the cache was
  /// dropped (in the old language) is not written back into it.
  static int _cacheGeneration = 0;

  /// The sub-categories cached for [categoryId], or null if not fetched yet.
  static List<SubCategory>? cachedFor(int categoryId) {
    final cached = _cache[categoryId];
    return cached == null ? null : UnmodifiableListView(cached);
  }

  /// Drops the session-wide cache so sub-categories are fetched again in the
  /// currently selected language (names are localized by the API).
  static void clearCache() {
    _cache.clear();
    _inFlight.clear();
    _cacheGeneration++;
  }

  // -------------------------------------------------------------- state ---

  /// The category of the latest request. Responses for any other category
  /// are dropped, so a slow answer never overwrites a newer selection.
  int? _categoryId;

  List<SubCategory> _subCategories = const [];

  /// Sub-categories of the last successful load (empty before / on failure).
  UnmodifiableListView<SubCategory> get subCategories =>
      UnmodifiableListView(_subCategories);

  /// Loads the sub-categories of [categoryId], from the session cache unless
  /// [forceRefresh].
  Future<void> getAllSubCategories({
    required int categoryId,
    bool forceRefresh = false,
  }) async {
    _categoryId = categoryId;

    final cached = _cache[categoryId];
    if (!forceRefresh && cached != null) {
      _emitSuccess(categoryId, cached);
      return;
    }

    _subCategories = const [];
    emit(GetAllSubCategoriesLoading(categoryId));

    final generation = _cacheGeneration;
    final request = _inFlight[categoryId] ??= _repo.getSubCategories(
      categoryId: categoryId,
    );
    final result = await request;
    if (identical(_inFlight[categoryId], request)) {
      _inFlight.remove(categoryId);
    }

    final data = result.fold((_) => null, (data) => data);
    final ok = data != null && data.status != false;
    // Cache a good answer even if this cubit no longer needs it.
    if (ok && generation == _cacheGeneration) {
      _cache[categoryId] = data.subCategories;
    }
    if (isClosed || _categoryId != categoryId) return;

    if (ok) {
      _emitSuccess(categoryId, data.subCategories);
    } else {
      _emitError(
        categoryId,
        result.fold((failure) => failure.errMessage, (data) => data.message),
      );
    }
  }

  void _emitSuccess(int categoryId, List<SubCategory> subCategories) {
    _subCategories = subCategories;
    emit(GetAllSubCategoriesSuccess(categoryId, subCategories));
  }

  void _emitError(int categoryId, String? message) {
    final error = (message?.trim().isNotEmpty ?? false)
        ? message!
        : LocaleKeys.errorUnexpected.tr();
    logWarning('AllSubCategoriesCubit($categoryId) failed: $error');
    _subCategories = const [];
    emit(GetAllSubCategoriesError(categoryId, error));
  }
}
