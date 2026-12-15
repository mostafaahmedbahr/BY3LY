import 'package:by3ly/features/layout/presentation/view_model/layout_cubit.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_states.dart';
import 'package:by3ly/features/layout/presentation/view_model/layout_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => LayoutCubit.pageIndex = LayoutTab.home);
  tearDown(() => LayoutCubit.pageIndex = LayoutTab.home);

  test('starts in LayoutInitState', () async {
    final cubit = LayoutCubit();
    expect(cubit.state, isA<LayoutInitState>());
    await cubit.close();
  });

  test('changeBottomNav updates pageIndex and emits the index', () async {
    final cubit = LayoutCubit();
    cubit.changeBottomNav(LayoutTab.search);
    expect(LayoutCubit.pageIndex, LayoutTab.search);
    final state = cubit.state;
    expect(state, isA<ChangeBottomNavState>());
    expect((state as ChangeBottomNavState).index, LayoutTab.search);
    await cubit.close();
  });

  test('changeBottomNav ignores out-of-range indexes', () async {
    final cubit = LayoutCubit();
    cubit.changeBottomNav(LayoutTab.count);
    cubit.changeBottomNav(-1);
    expect(LayoutCubit.pageIndex, LayoutTab.home);
    expect(cubit.state, isA<LayoutInitState>());
    await cubit.close();
  });

  test('only chat, ads and account require login', () {
    expect(LayoutTab.requiresLogin(LayoutTab.home), isFalse);
    expect(LayoutTab.requiresLogin(LayoutTab.search), isFalse);
    expect(LayoutTab.requiresLogin(LayoutTab.chat), isTrue);
    expect(LayoutTab.requiresLogin(LayoutTab.ads), isTrue);
    expect(LayoutTab.requiresLogin(LayoutTab.account), isTrue);
  });
}
