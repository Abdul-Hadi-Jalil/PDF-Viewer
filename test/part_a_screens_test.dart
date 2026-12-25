import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/app/theme/app_theme.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/screens/compress_screen.dart';
import 'package:pdf_viewer/screens/redact_screen.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';
import 'package:pdf_viewer/widgets/compress/compress_option_tile.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';
import 'package:pdf_viewer/widgets/redact/redact_page_view.dart';

import 'helpers/fakes.dart';

void main() {
  PdfPreviewBuilder.enabled = false;
  final lease = pdf('$root/Docs/Lease agreement.pdf', size: 4404019); // 4.2 MB

  FilesController controller() => FilesController(
    permissionService: FakePermissionService(StorageAccess.granted),
    scanService: FakeScanService(scanOf([lease])),
    historyService: FakeHistoryService(),
    favoritesService: FakeFavoritesService(),
    statFile: (path) => path == lease.path ? lease : pdf(path),
  );

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: screen));
    await tester.pumpAndSettle();
  }

  testWidgets('Compress shows levels, the size and the warning', (tester) async {
    final c = controller();
    await c.init();
    await pump(tester, CompressScreen(controller: c, paths: [lease.path]));

    expect(find.text('Size now: 4.2 MB'), findsOneWidget);
    expect(find.text('Smallest file'), findsOneWidget);
    expect(find.text('Balanced'), findsOneWidget);
    expect(find.text('Best quality'), findsOneWidget);
    expect(find.textContaining('Pages become pictures'), findsOneWidget);
    expect(find.text('Make a smaller copy'), findsOneWidget);

    await tester.tap(find.text('Best quality'));
    await tester.pump();
    CompressOptionTile tile(String label) =>
        tester.widget(find.widgetWithText(CompressOptionTile, label));
    expect(tile('Best quality').selected, isTrue);
    expect(tile('Balanced').selected, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Redact: drawing a box allows saving, undo removes it', (tester) async {
    final c = controller();
    await c.init();
    await pump(tester, RedactScreen(controller: c, path: lease.path));

    expect(find.text('Drag over anything you want to hide'), findsOneWidget);
    final save = find.widgetWithText(InkWell, 'Save a copy');
    expect(tester.widget<InkWell>(save).onTap, isNull);

    final page = tester.getRect(find.byType(RedactPageView));
    await tester.dragFrom(page.center - const Offset(60, 40), const Offset(120, 80));
    await tester.pumpAndSettle();
    expect(find.text('1 box on 1 page'), findsOneWidget);
    expect(tester.widget<InkWell>(save).onTap, isNotNull);

    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Drag over anything you want to hide'), findsOneWidget);
  });
}
