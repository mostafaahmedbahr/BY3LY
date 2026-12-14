abstract class SeeAllBestViewStates {}

class SeeAllBestViewInitialState extends SeeAllBestViewStates {
  @override
  String toString() => 'SeeAllBestViewInitialState';
}

class SeeAllBestViewLoadingState extends SeeAllBestViewStates {
  @override
  String toString() => 'SeeAllBestViewLoadingState';
}

class SeeAllBestViewSuccessState extends SeeAllBestViewStates {
  @override
  String toString() => 'SeeAllBestViewSuccessState';
}

class SeeAllBestViewErrorState extends SeeAllBestViewStates {
  SeeAllBestViewErrorState(this.error);
  final String error;

  @override
  String toString() => 'SeeAllBestViewErrorState(error: $error)';
}

/// Silent background state for "load more" — the grid stays on screen.
class SeeAllBestViewPaginatingState extends SeeAllBestViewStates {
  @override
  String toString() => 'SeeAllBestViewPaginatingState';
}

class SeeAllBestViewPaginationErrorState extends SeeAllBestViewStates {
  SeeAllBestViewPaginationErrorState(this.error);
  final String error;

  @override
  String toString() => 'SeeAllBestViewPaginationErrorState(error: $error)';
}
