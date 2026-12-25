import 'package:flutter/foundation.dart';
import 'package:pdf_viewer/models/page_edit.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';

/// State of "Organise pages": the page list, selection and undo history.
class OrganizeController extends ChangeNotifier {
  OrganizeController({
    required this.path,
    this.editService = const PdfEditService(),
  });

  final String path;
  final PdfEditService editService;

  List<PageEdit> _pages = [];
  final Set<int> _selected = {};
  final List<List<PageEdit>> _past = [];
  int _nextId = 0;
  bool _loaded = false;
  bool _saving = false;

  List<PageEdit> get pages => List.unmodifiable(_pages);
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get loaded => _loaded;
  bool get saving => _saving;
  bool get hasSelection => _selected.isNotEmpty;
  bool get canUndo => _past.isNotEmpty;

  /// True when the pages differ from the file.
  bool get changed => _past.isNotEmpty;

  bool get canSave => changed && _pages.isNotEmpty && !_saving;

  String get status => _selected.isEmpty
      ? 'Tap pages to select them'
      : '${_selected.length} selected';

  /// Starts with the file's [pageCount] pages in order. Called once.
  void load(int pageCount) {
    if (_loaded) return;
    _pages = [
      for (var i = 0; i < pageCount; i++) PageEdit(id: _nextId++, sourceIndex: i),
    ];
    _loaded = true;
    notifyListeners();
  }

  bool isSelected(PageEdit page) => _selected.contains(page.id);

  void toggle(PageEdit page) {
    if (!_selected.remove(page.id)) _selected.add(page.id);
    notifyListeners();
  }

  void rotate() => _change([
    for (final p in _pages) isSelected(p) ? p.rotated() : p,
  ]);

  /// Each selected page moves one place earlier, past an unselected page.
  void moveUp() {
    final a = [..._pages];
    for (var i = 1; i < a.length; i++) {
      if (isSelected(a[i]) && !isSelected(a[i - 1])) {
        final t = a[i - 1];
        a[i - 1] = a[i];
        a[i] = t;
      }
    }
    _change(a);
  }

  /// Puts a copy right after each selected page.
  void duplicate() => _change([
    for (final p in _pages) ...[
      p,
      if (isSelected(p))
        PageEdit(id: _nextId++, sourceIndex: p.sourceIndex, quarterTurns: p.quarterTurns),
    ],
  ]);

  void delete() {
    _change(_pages.where((p) => !isSelected(p)).toList());
    _selected.clear();
    notifyListeners();
  }

  void undo() {
    if (_past.isEmpty) return;
    _pages = _past.removeLast();
    _selected.retainAll(_pages.map((p) => p.id));
    notifyListeners();
  }

  void _change(List<PageEdit> next) {
    if (_selected.isEmpty || listEquals(next, _pages)) return;
    _past.add(_pages);
    _pages = next;
    notifyListeners();
  }

  /// Writes the pages back into the file.
  Future<void> save() async {
    if (!canSave) return;
    _saving = true;
    notifyListeners();
    try {
      await editService.applyPageEdits(path, _pages, path);
      _past.clear();
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
