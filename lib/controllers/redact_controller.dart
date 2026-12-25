import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart';

/// State of the Redact screen: current page, the black boxes on each page,
/// and undo. Boxes are fractions of the page (0–1, from the top left).
class RedactController extends ChangeNotifier {
  RedactController({required int pageCount}) : _pageCount = pageCount;

  int _pageCount;
  int get pageCount => _pageCount;

  /// Called once the file has opened and its real page count is known.
  /// Does not notify: it is called while building.
  void setPageCount(int count) {
    _pageCount = count < 1 ? 1 : count;
    if (_page > _pageCount) _page = _pageCount;
  }

  /// Boxes smaller than this (as a page fraction) are treated as stray taps.
  static const minSize = 0.01;

  final Map<int, List<Rect>> _boxes = {};
  final List<int> _history = [];
  int _page = 1;

  int get page => _page;
  bool get canGoBack => _page > 1;
  bool get canGoForward => _page < pageCount;
  bool get canUndo => _history.isNotEmpty;
  bool get canSave => _history.isNotEmpty;

  List<Rect> boxesOn(int page) => List.unmodifiable(_boxes[page] ?? const []);

  /// Pages with boxes → their boxes.
  Map<int, List<Rect>> get allBoxes => {
    for (final e in _boxes.entries)
      if (e.value.isNotEmpty) e.key: List.unmodifiable(e.value),
  };

  int get boxCount => _history.length;

  int get pagesChanged => allBoxes.length;

  String get status {
    if (boxCount == 0) return 'Drag over anything you want to hide';
    final boxes = boxCount == 1 ? '1 box' : '$boxCount boxes';
    final pages = pagesChanged == 1 ? '1 page' : '$pagesChanged pages';
    return '$boxes on $pages';
  }

  void goTo(int page) {
    final next = page.clamp(1, pageCount);
    if (next == _page) return;
    _page = next;
    notifyListeners();
  }

  /// Adds a box on the current page from two corner points (page fractions).
  /// Returns false when the box was too small to keep.
  bool addBox(Offset a, Offset b) {
    final box = Rect.fromPoints(_clamp(a), _clamp(b));
    if (box.width < minSize || box.height < minSize) return false;
    (_boxes[_page] ??= []).add(box);
    _history.add(_page);
    notifyListeners();
    return true;
  }

  /// Removes the last box drawn, and shows its page.
  void undo() {
    if (_history.isEmpty) return;
    final page = _history.removeLast();
    _boxes[page]?.removeLast();
    _page = page;
    notifyListeners();
  }

  Offset _clamp(Offset o) => Offset(o.dx.clamp(0.0, 1.0), o.dy.clamp(0.0, 1.0));
}
