abstract class SearchStates {}

class SearchInitialState extends SearchStates {
  @override
  String toString() => 'SearchInitialState';
}

/// First page is loading (full-screen shimmer when nothing is on screen).
class SearchLoadingState extends SearchStates {
  @override
  String toString() => 'SearchLoadingState';
}

class SearchSuccessState extends SearchStates {
  @override
  String toString() => 'SearchSuccessState';
}

class SearchErrorState extends SearchStates {
  SearchErrorState(this.error);
  final String error;

  @override
  String toString() => 'SearchErrorState(error: $error)';
}

/// Next page is loading — the list stays on screen with a footer loader.
class SearchPaginatingState extends SearchStates {
  @override
  String toString() => 'SearchPaginatingState';
}

/// Next page failed — the list stays on screen with a footer retry.
class SearchPaginationErrorState extends SearchStates {
  SearchPaginationErrorState(this.error);
  final String error;

  @override
  String toString() => 'SearchPaginationErrorState(error: $error)';
}

/// The server-side filter changed (the filter button and chips rebuild).
class SearchFilterChangedState extends SearchStates {
  @override
  String toString() => 'SearchFilterChangedState';
}
