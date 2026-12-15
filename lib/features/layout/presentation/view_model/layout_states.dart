abstract class LayoutStates {}

class LayoutInitState extends LayoutStates {}

class ChangeBottomNavState extends LayoutStates {
  ChangeBottomNavState(this.index);

  final int index;

  @override
  String toString() => 'ChangeBottomNavState(index: $index)';
}
