import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_viewer/controllers/files_controller.dart';
import 'package:pdf_viewer/main.dart';
import 'package:pdf_viewer/models/reading_history_entry.dart';
import 'package:pdf_viewer/services/storage_permission_service.dart';
import 'package:pdf_viewer/widgets/files/pdf_preview_builder.dart';

import 'helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PdfPreviewBuilder.enabled = false;
  const channel = MethodChannel('aifile/pdf');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() => messenger.setMockMethodCallHandler(channel, (_) async => null));
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  final now = DateTime.now();
  final files = [
    pdf('$root/Documents/Home/Lease agreement.pdf', size: 1468006, modified: now),
    pdf('$root/Documents/Study/Field Guide to Rivers.pdf', modified: now),
    pdf('$root/Receipts/Electricity bill.pdf', modified: DateTime(2026, 12, 21)),
  ];

  Future<FilesController> pumpHome(
    WidgetTester tester, {
    StorageAccess access = StorageAccess.granted,
    List<ReadingHistoryEntry>? history,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final controller = FilesController(
      permissionService: FakePermissionService(access),
      scanService: FakeScanService(scanOf(files)),
      historyService: FakeHistoryService(history),
      favoritesService: FakeFavoritesService(),
      textIndex: FakeTextIndex({
        files[0].path: ['Monthly rent is due on the first day of each month.'],
      }),
      statFile: (path) => files.firstWhere(
        (f) => f.path == path,
        orElse: () => pdf(path),
      ),
    );
    await tester.pumpWidget(PDFViewer(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('shows folders and files when access is granted', (tester) async {
    await pumpHome(tester);

    expect(find.text('Phone storage'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('2 files'), findsOneWidget);
    expect(find.text('Receipts'), findsOneWidget);
    expect(find.text('Newest first'), findsOneWidget);
    expect(find.text('Lease agreement.pdf'), findsOneWidget);
    expect(find.text('1.4 MB, today'), findsOneWidget);
    expect(find.text('Continue reading'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows Continue reading with progress', (tester) async {
    await pumpHome(
      tester,
      history: [
        ReadingHistoryEntry(
          path: files[1].path,
          lastPage: 18,
          pageCount: 48,
          openedAt: now,
        ),
      ],
    );

    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('Field Guide to Rivers'), findsOneWidget);
    expect(find.text('18 of 48'), findsOneWidget);
  });

  testWidgets('asks for access when it is denied', (tester) async {
    await pumpHome(tester, access: StorageAccess.denied);

    expect(find.text('Allow access'), findsOneWidget);
    expect(find.text('Open a file'), findsOneWidget);
    expect(find.text('Newest first'), findsNothing);
  });

  testWidgets('opens a folder and goes back with the breadcrumb',
      (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);

    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();
    expect(find.text('Field Guide to Rivers.pdf'), findsOneWidget);

    // Deep paths scroll so the current folder stays visible.
    await tester.ensureVisible(find.text('Phone storage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phone storage'));
    await tester.pumpAndSettle();
    expect(find.text('Newest first'), findsOneWidget);
    expect(find.text('Receipts'), findsOneWidget);
  });

  testWidgets('switching sort order changes the list', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Newest first'));
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    final top = tester.getTopLeft(find.text('Electricity bill.pdf')).dy;
    final lease = tester.getTopLeft(find.text('Lease agreement.pdf')).dy;
    expect(top, lessThan(lease));
  });

  testWidgets('Tools tab shows working tools and Soon labels', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Tools').last);
    await tester.pumpAndSettle();

    expect(find.text('Merge'), findsOneWidget);
    expect(find.text('Split'), findsOneWidget);
    expect(find.text('From images'), findsOneWidget);
    expect(find.text('Soon'), findsNWidgets(2));
    expect(find.text('Redact'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Lock'));
    await tester.pump();
    expect(find.textContaining('coming soon', findRichText: true), findsWidgets);
  });

  testWidgets('Search finds words inside a PDF and file names',
      (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rent');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('1 match'), findsOneWidget);
    expect(find.textContaining('Page 1', findRichText: true), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
