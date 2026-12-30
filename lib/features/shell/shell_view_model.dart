import 'package:flutter/foundation.dart';

enum AppTab { home, explore, messages, account }

class ShellViewModel extends ChangeNotifier {
  AppTab _tab = AppTab.home;
  AppTab get tab => _tab;

  void select(AppTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
