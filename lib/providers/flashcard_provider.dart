import 'dart:math';

import 'package:flutter/foundation.dart';

import '../database/db_helper.dart';
import '../models/flashcard_model.dart';

class FlashcardProvider extends ChangeNotifier {
  final List<FlashcardModel> _deck = [];
  int _cursor = 0;
  int _knownSession = 0;
  int _unknownSession = 0;

  List<FlashcardModel> get deck => List.unmodifiable(_deck);
  int get cursor => _cursor;
  FlashcardModel? get current {
    if (_deck.isEmpty || _cursor >= _deck.length) return null;
    return _deck[_cursor];
  }
  int get total => _deck.length;
  int get knownSession => _knownSession;
  int get unknownSession => _unknownSession;

  Future<void> loadDeck(int subjectId, {List<int>? materialIds}) async {
    final rows = (materialIds != null && materialIds.isNotEmpty)
        ? await DbHelper.instance.getFlashcardsForMaterials(materialIds)
        : await DbHelper.instance.getFlashcardsForSubject(subjectId);
    final list = rows.map(FlashcardModel.fromMap).toList();
    list.removeWhere((c) => c.subjectId != subjectId);
    list.sort((a, b) {
      final wa = a.unknownCount - a.knownCount;
      final wb = b.unknownCount - b.knownCount;
      if (wa != wb) return wb.compareTo(wa);
      return Random().nextBool() ? 1 : -1;
    });
    _deck
      ..clear()
      ..addAll(list);
    _cursor = 0;
    _knownSession = 0;
    _unknownSession = 0;
    notifyListeners();
  }

  void clear() {
    _deck.clear();
    _cursor = 0;
    _knownSession = 0;
    _unknownSession = 0;
    notifyListeners();
  }

  Future<void> markKnown(int cardId) async {
    await DbHelper.instance.incrementFlashcardKnown(cardId);
    _knownSession++;
    _advanceAfterReview();
  }

  Future<void> markUnknown(int cardId) async {
    await DbHelper.instance.incrementFlashcardUnknown(cardId);
    _unknownSession++;
    _advanceAfterReview();
  }

  void _advanceAfterReview() {
    if (_deck.isEmpty) return;
    if (_cursor < _deck.length - 1) {
      _cursor++;
    } else {
      _cursor = _deck.length;
    }
    notifyListeners();
  }

  bool get isFinished => _deck.isNotEmpty && _cursor >= _deck.length;

  /// Reload only unknown-heavy cards after a full pass.
  Future<void> retryUnknownOnly(int subjectId, {List<int>? materialIds}) async {
    await loadDeck(subjectId, materialIds: materialIds);
    _deck.removeWhere((c) => c.unknownCount == 0);
    if (_deck.isEmpty) {
      await loadDeck(subjectId, materialIds: materialIds);
    }
    _cursor = 0;
    _knownSession = 0;
    _unknownSession = 0;
    notifyListeners();
  }
}
