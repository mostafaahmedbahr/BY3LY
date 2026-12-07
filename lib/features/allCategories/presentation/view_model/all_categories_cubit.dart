import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/features/allCategories/data/models/all_categories_model.dart';
import 'package:by3ly/features/allCategories/data/repos/all_categories_repo.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_states.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';

class AllCategoriesCubit extends Cubit<AllCategoriesStates> {
  AllCategoriesCubit(this.allCategoriesRepo) : super(AllCategoriesInitState());

  static AllCategoriesCubit get(BuildContext context) =>
      BlocProvider.of<AllCategoriesCubit>(context);

  final AllCategoriesRepo allCategoriesRepo;
  AllCategoriesModel? allCategoriesModel;

  List<Categories> allCategoriesList = [];

  /// Session-wide cache: categories are fetched once, later screens
  /// reuse them instead of calling the API on every open.
  static AllCategoriesModel? cachedModel;

  /// In-flight request shared by all instances: parallel callers join
  /// it instead of firing duplicate network calls.
  static Future<Either<Failure, AllCategoriesModel>>? _inFlight;

  /// Drops the session-wide cache so the list is fetched again in the
  /// currently selected language (category names come from the API and
  /// are localized through the `Accept-Language` header).
  static void clearCache() {
    cachedModel = null;
    _inFlight = null;
  }

  Future<void> getAllCategories({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = cachedModel ?? allCategoriesModel;
      if (cached?.data?.categories?.isNotEmpty == true) {
        allCategoriesModel = cached;
        allCategoriesList = [...?cached?.data?.categories];
        emit(GetAllCategoriesSuccess(cached!));
        return;
      }
    }
    emit(GetAllCategoriesLoading());
    _inFlight ??= allCategoriesRepo.getAllCategories();
    final result = await _inFlight!;
    _inFlight = null;
    return result.fold(
      (failure) {
        emit(GetAllCategoriesError(failure.errMessage));
      },
      (data) {
        allCategoriesModel = data;
        cachedModel = data;
        allCategoriesList = [...?data.data?.categories];
        emit(GetAllCategoriesSuccess(data));
      },
    );
  }
}
