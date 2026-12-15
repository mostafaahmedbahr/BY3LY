/// Indexes of the bottom navigation tabs in [LayoutView].
abstract final class LayoutTab {
  static const int home = 0;
  static const int chat = 1;
  static const int search = 2;
  static const int ads = 3;
  static const int account = 4;

  static const int count = 5;

  /// Guests may only browse home and search; every other tab needs login.
  static bool requiresLogin(int index) =>
      index == chat || index == ads || index == account;
}
