import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/controllers/redact_controller.dart';

void main() {
  test('adds boxes per page and reports them', () {
    final c = RedactController(pageCount: 3);
    expect(c.canSave, isFalse);
    expect(c.status, 'Drag over anything you want to hide');

    expect(c.addBox(const Offset(0.5, 0.5), const Offset(0.1, 0.2)), isTrue);
    expect(c.boxesOn(1).single, const Rect.fromLTRB(0.1, 0.2, 0.5, 0.5));
    c.goTo(3);
    c.addBox(const Offset(0, 0), const Offset(0.3, 0.3));
    c.addBox(const Offset(0.4, 0.4), const Offset(0.6, 0.6));

    expect(c.status, '3 boxes on 2 pages');
    expect(c.allBoxes.keys, [1, 3]);
    expect(c.canSave, isTrue);
  });

  test('ignores taps and keeps boxes on the page', () {
    final c = RedactController(pageCount: 1);
    expect(c.addBox(const Offset(0.5, 0.5), const Offset(0.502, 0.6)), isFalse);
    c.addBox(const Offset(-1, -1), const Offset(2, 0.5));
    expect(c.boxesOn(1).single, const Rect.fromLTRB(0, 0, 1, 0.5));
  });

  test('undo removes the last box and shows its page', () {
    final c = RedactController(pageCount: 4);
    c.goTo(2);
    c.addBox(const Offset(0, 0), const Offset(0.5, 0.5));
    c.goTo(4);
    c.undo();
    expect(c.page, 2);
    expect(c.boxesOn(2), isEmpty);
    expect(c.canUndo, isFalse);
  });

  test('page stays in range', () {
    final c = RedactController(pageCount: 1)..setPageCount(5);
    c.goTo(9);
    expect(c.page, 5);
    c.setPageCount(2);
    expect(c.page, 2);
    c.goTo(0);
    expect(c.page, 1);
    expect(c.canGoBack, isFalse);
  });
}
