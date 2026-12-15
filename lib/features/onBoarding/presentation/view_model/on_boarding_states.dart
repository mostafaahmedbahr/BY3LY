abstract class OnBoardingStates {
  const OnBoardingStates(this.index);

  /// Index of the slide currently shown.
  final int index;
}

class OnBoardingInitState extends OnBoardingStates {
  const OnBoardingInitState() : super(0);
}

class OnBoardingPageChangedState extends OnBoardingStates {
  const OnBoardingPageChangedState(super.index);

  @override
  String toString() => 'OnBoardingPageChangedState(index: $index)';
}
