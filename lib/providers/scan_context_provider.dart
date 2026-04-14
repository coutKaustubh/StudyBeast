import 'package:flutter/foundation.dart';

/// When user taps "Scan notes" from a subject, preset the scan tab subject dropdown.
class ScanContextProvider extends ChangeNotifier {
  int? _presetSubjectId;

  int? get presetSubjectId => _presetSubjectId;

  void setPresetSubject(int? id) {
    _presetSubjectId = id;
    notifyListeners();
  }

  int? takePresetSubject() {
    final v = _presetSubjectId;
    _presetSubjectId = null;
    notifyListeners();
    return v;
  }
}
