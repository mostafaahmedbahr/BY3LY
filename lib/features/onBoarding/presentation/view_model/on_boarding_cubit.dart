import 'package:flutter_bloc/flutter_bloc.dart';

import 'on_boarding_slide_data.dart';
import 'on_boarding_states.dart';

class OnBoardingCubit extends Cubit<OnBoardingStates> {
  OnBoardingCubit({this.slides = OnBoardingSlideData.all})
    : super(const OnBoardingInitState());

  final List<OnBoardingSlideData> slides;

  int get currentIndex => state.index;

  bool get isLast => currentIndex == slides.length - 1;

  void changePage(int index) {
    if (index < 0 || index >= slides.length || index == currentIndex) return;
    emit(OnBoardingPageChangedState(index));
  }
}
