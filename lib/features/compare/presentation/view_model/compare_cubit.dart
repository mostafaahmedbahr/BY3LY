import 'package:by3ly/core/shared_cubits/session_scoped.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/compare_model.dart';
import '../../data/repos/compare_repos.dart';
import 'compare_states.dart';

/// App-wide compare basket: up to [maxItems] product ids picked from the
/// details page, plus their side-by-side data once loaded.
class CompareCubit extends Cubit<CompareStates>
    with SessionScoped<CompareStates> {
  CompareCubit(this._repo) : super(CompareInitial()) {
    listenForLogout();
  }

  /// Max products in one comparison.
  static const int maxItems = 2;

  final CompareRepos _repo;
  final List<int> _basket = [];
  List<CompareProduct> _products = const [];
  int _request = 0;

  List<int> get basketIds => List.unmodifiable(_basket);
  bool isInBasket(int productId) => _basket.contains(productId);
  bool get isBasketFull => _basket.length >= maxItems;

  /// Loaded products that are still in the basket. Removing one product
  /// keeps the other on screen.
  List<CompareProduct> get products =>
      _products.where((p) => _basket.contains(p.id)).toList(growable: false);

  /// Adds [productId], or removes it when already picked. A full basket
  /// drops its oldest pick so the flow never dead-ends. Returns whether the
  /// product is in the basket afterwards.
  bool toggleBasket(int productId) {
    if (_basket.remove(productId)) {
      _basketChanged();
      return false;
    }
    if (isBasketFull) _basket.removeAt(0);
    _basket.add(productId);
    _basketChanged();
    return true;
  }

  void removeFromBasket(int productId) {
    if (_basket.remove(productId)) _basketChanged();
  }

  void clearBasket() {
    _basket.clear();
    _products = const [];
    _request++; // Ignore a load still running.
    _basketChanged();
  }

  /// Loads the basket's products. Does nothing until the basket is full.
  Future<void> fetchComparison() async {
    if (!isBasketFull) return;
    final request = ++_request;
    emit(CompareLoading());
    final result = await _repo.compareProducts(productIds: basketIds);
    if (isClosed || request != _request) return;
    result.fold((failure) => emit(CompareLoadFailed(failure.errMessage)), (
      products,
    ) {
      _products = products;
      emit(CompareLoaded(products));
    });
  }

  @override
  void onLoggedOut() {
    _basket.clear();
    _products = const [];
    _request++; // Ignore a load still running.
    emit(CompareInitial());
  }

  void _basketChanged() => emit(CompareBasketChanged(basketIds));
}
