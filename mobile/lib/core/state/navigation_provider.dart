import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedTabProvider = NotifierProvider<SelectedTabController, int>(
  SelectedTabController.new,
);

class SelectedTabController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final wardrobeFavoritesOnlyProvider =
    NotifierProvider<WardrobeFavoritesOnlyController, bool>(
      WardrobeFavoritesOnlyController.new,
    );

class WardrobeFavoritesOnlyController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}
