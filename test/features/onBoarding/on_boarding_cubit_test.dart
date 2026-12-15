import 'package:by3ly/features/onBoarding/presentation/view_model/on_boarding_cubit.dart';
import 'package:by3ly/features/onBoarding/presentation/view_model/on_boarding_slide_data.dart';
import 'package:by3ly/features/onBoarding/presentation/view_model/on_boarding_states.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts on the first slide', () async {
    final cubit = OnBoardingCubit();
    expect(cubit.state, isA<OnBoardingInitState>());
    expect(cubit.currentIndex, 0);
    expect(cubit.isLast, isFalse);
    expect(cubit.slides, OnBoardingSlideData.all);
    await cubit.close();
  });

  test('changePage emits the new index and flags the last slide', () async {
    final cubit = OnBoardingCubit();
    cubit.changePage(cubit.slides.length - 1);
    expect(cubit.state, isA<OnBoardingPageChangedState>());
    expect(cubit.currentIndex, cubit.slides.length - 1);
    expect(cubit.isLast, isTrue);
    await cubit.close();
  });

  test('changePage ignores out-of-range and unchanged indexes', () async {
    final cubit = OnBoardingCubit();
    cubit.changePage(-1);
    cubit.changePage(cubit.slides.length);
    cubit.changePage(0);
    expect(cubit.state, isA<OnBoardingInitState>());
    await cubit.close();
  });
}
