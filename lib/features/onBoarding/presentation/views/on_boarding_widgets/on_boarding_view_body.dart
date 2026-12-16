import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/on_boarding_cubit.dart';
import '../../view_model/on_boarding_states.dart';
import 'on_boarding_cta_button.dart';
import 'on_boarding_indicator.dart';
import 'on_boarding_slide.dart';
import 'on_boarding_top_bar.dart';

class OnBoardingViewBody extends StatefulWidget {
  const OnBoardingViewBody({super.key});

  @override
  State<OnBoardingViewBody> createState() => _OnBoardingViewBodyState();
}

class _OnBoardingViewBodyState extends State<OnBoardingViewBody> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finish() => context.pushNamedAndRemoveAll(Routes.loginView);

  void _onSkip() {
    HapticFeedback.lightImpact();
    _finish();
  }

  void _onNext() {
    if (context.read<OnBoardingCubit>().isLast) {
      HapticFeedback.mediumImpact();
      _finish();
      return;
    }
    HapticFeedback.lightImpact();
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnBoardingCubit>();
    return BlocBuilder<OnBoardingCubit, OnBoardingStates>(
      builder: (context, state) {
        final isLast = cubit.isLast;
        return Column(
          children: [
            OnBoardingTopBar(onSkip: isLast ? null : _onSkip),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: cubit.slides.length,
                onPageChanged: cubit.changePage,
                itemBuilder: (_, index) =>
                    OnBoardingSlide(slide: cubit.slides[index]),
              ),
            ),
            OnBoardingIndicator(
              count: cubit.slides.length,
              currentIndex: state.index,
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: OnBoardingCtaButton(isLast: isLast, onTap: _onNext),
            ),
          ],
        );
      },
    );
  }
}
