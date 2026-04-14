import 'package:flutter/foundation.dart';

/// Drives the main shell tab index so child screens (e.g. dashboard) can switch tabs.
class HomeNavProvider extends ChangeNotifier {
  int _index = 0;

  int get index => _index;

  void setIndex(int i) {
    if (i < 0 || i > 4) return;
    if (_index == i) return;
    _index = i;
    notifyListeners();
  }
}
