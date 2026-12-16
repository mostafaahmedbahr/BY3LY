import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'layout_states.dart';
import 'layout_tab.dart';

class LayoutCubit extends Cubit<LayoutStates> {
  LayoutCubit() : super(LayoutInitState());

  /// Selected tab. Static so logout / session-expiry code without a
  /// [BuildContext] can reset it to [LayoutTab.home].
  static int pageIndex = LayoutTab.home;

  void changeBottomNav(int index) {
    if (index < 0 || index >= LayoutTab.count) return;
    pageIndex = index;
    emit(ChangeBottomNavState(index));
  }
}
