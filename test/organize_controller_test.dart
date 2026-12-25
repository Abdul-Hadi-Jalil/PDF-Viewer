import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/controllers/organize_controller.dart';
import 'package:pdf_viewer/models/page_edit.dart';
import 'package:pdf_viewer/services/pdf_edit_service.dart';

class _RecordingEditService extends PdfEditService {
  List<PageEdit>? written;
  String? out;

  @override
  Future<void> applyPageEdits(String path, List<PageEdit> edits, String outPath) async {
    written = edits;
    out = outPath;
  }
}

void main() {
  OrganizeController make([PdfEditService? edit]) =>
      OrganizeController(path: '/a.pdf', editService: edit ?? const PdfEditService())
        ..load(4);

  List<int> order(OrganizeController c) => [for (final p in c.pages) p.sourceIndex];

  test('starts in file order with nothing to save', () {
    final c = make();
    expect(order(c), [0, 1, 2, 3]);
    expect(c.canSave, isFalse);
    expect(c.status, 'Tap pages to select them');
  });

  test('moves selected pages up, rotates and undoes', () {
    final c = make();
    c.toggle(c.pages[2]);
    expect(c.status, '1 selected');

    c.moveUp();
    expect(order(c), [0, 2, 1, 3]);
    c.rotate();
    expect(c.pages[1].quarterTurns, 1);
    expect(c.canSave, isTrue);

    c.undo();
    expect(c.pages[1].quarterTurns, 0);
    c.undo();
    expect(order(c), [0, 1, 2, 3]);
    expect(c.canSave, isFalse);
  });

  test('duplicates and deletes selected pages', () {
    final c = make();
    c.toggle(c.pages[0]);
    c.duplicate();
    expect(order(c), [0, 0, 1, 2, 3]);

    c.delete();
    expect(order(c), [0, 1, 2, 3]);
    expect(c.hasSelection, isFalse);
  });

  test('does nothing without a selection', () {
    final c = make();
    c.rotate();
    c.moveUp();
    expect(c.canUndo, isFalse);
  });

  test('save writes the pages over the same file', () async {
    final edit = _RecordingEditService();
    final c = make(edit);
    c.toggle(c.pages[3]);
    c.moveUp();
    await c.save();

    expect(edit.out, '/a.pdf');
    expect(edit.written!.map((p) => p.sourceIndex), [0, 1, 3, 2]);
    expect(c.changed, isFalse);
  });
}
