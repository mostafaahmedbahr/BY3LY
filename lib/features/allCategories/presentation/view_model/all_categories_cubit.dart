import 'dart:collection';

import 'package:by3ly/core/extensions/log.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../data/models/all_categories_model.dart';
import '../../data/repos/all_categories_repo.dart';
import 'all_categories_states.dart';

/// Top-level categories, shared by the "all categories" screen, the add-ad
/// form and the products filter sheet.
///
/// Categories are fetched once per session and kept in a static cache, so
/// every later screen reuses them instead of calling the API again.
class AllCategoriesCubit extends Cubit<AllCategoriesStates> {
  AllCategoriesCubit(this._repo) : super(AllCategoriesInitState());

  static AllCategoriesCubit get(BuildContext context) =>
      BlocProvider.of<AllCategoriesCubit>(context);

  final AllCategoriesRepo _repo;

  static const String _fallbackError = 'Something went wrong';

  // ------------------------------------------------------ session cache ---

  static List<MainCategory>? _cache;

  /// In-flight request shared by all instances: parallel callers join it
  /// instead of firing duplicate network calls.
  static Future<Either<Failure, AllCategoriesModel>>? _inFlight;

  /// Bumped by [clearCache] so a response that was requested before the
  /// cache was dropped (in the old language) is not written back into it.
  static int _cacheGeneration = 0;

  /// The categories cached for this session, or null before the first
  /// successful fetch.
  static List<MainCategory>? get cachedCategories =>
      _cache == null ? null : UnmodifiableListView(_cache!);

  /// Drops the session-wide cache so the list is fetched again in the
  /// currently selected language (category names come from the API and
  /// are localized through the `Accept-Language` header).
  static void clearCache() {
    _cache = null;
    _inFlight = null;
    _cacheGeneration++;
  }

  // -------------------------------------------------------------- state ---

  List<MainCategory> _categories = const [];

  /// Categories of the last successful load (empty before / on failure).
  UnmodifiableListView<MainCategory> get categories =>
      UnmodifiableListView(_categories);

  /// Loads the categories, from the session cache unless [forceRefresh].
  Future<void> getAllCategories({bool forceRefresh = false}) async {
    final cached = _cache;
    if (!forceRefresh && cached != null && cached.isNotEmpty) {
      _emitSuccess(cached);
      return;
    }

    emit(GetAllCategoriesLoading());
    final generation = _cacheGeneration;
    final request = _inFlight ??= _repo.getAllCategories();
    final result = await request;
    if (identical(_inFlight, request)) _inFlight = null;
    if (isClosed) return;

    result.fold((failure) => _emitError(failure.errMessage), (data) {
      if (data.status == false) {
        _emitError(data.message);
        return;
      }
      if (generation == _cacheGeneration) _cache = data.categories;
      _emitSuccess(data.categories);
    });
  }

  void _emitSuccess(List<MainCategory> categories) {
    _categories = categories;
    emit(GetAllCategoriesSuccess(categories));
  }

  void _emitError(String? message) {
    final error = (message?.trim().isNotEmpty ?? false)
        ? message!
        : _fallbackError;
    logWarning('AllCategoriesCubit getAllCategories failed: $error');
    emit(GetAllCategoriesError(error));
  }
}
