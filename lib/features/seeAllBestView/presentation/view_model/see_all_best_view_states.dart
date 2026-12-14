abstract class SeeAllBestViewStates {}

class SeeAllBestViewInitialState extends SeeAllBestViewStates {}

/// First page is loading — the screen shows the skeleton.
class SeeAllBestViewLoadingState extends SeeAllBestViewStates {}

class SeeAllBestViewSuccessState extends SeeAllBestViewStates {}

class SeeAllBestViewErrorState extends SeeAllBestViewStates {
  SeeAllBestViewErrorState(this.error);
  final String error;
}

/// Next page is loading in the background — the grid stays on screen.
class SeeAllBestViewPaginatingState extends SeeAllBestViewStates {}

class SeeAllBestViewPaginationErrorState extends SeeAllBestViewStates {
  SeeAllBestViewPaginationErrorState(this.error);
  final String error;
}
