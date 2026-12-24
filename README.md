# PDF Viewer

A Flutter PDF reader that finds the PDFs in your phone's folders, remembers where you stopped reading, and opens PDFs from other apps through Android intents. The project demonstrates storage scanning, native-to-Flutter communication, and customized document scrolling.

## Mobile interface preview

The Files screen shows a "Continue reading" card, the phone's folders that contain PDFs, and every PDF on the device, newest first. It follows this design reference:

<p align="center">
  <img src="docs/plans/assets/home-screen-redesign-reference.png" alt="Files screen design: Continue reading card, folder grid and recent PDF list" width="360">
</p>

## Features

- Files home screen: Continue reading (with page progress), device folders with PDF counts, and every PDF on the phone with thumbnails, page counts, sorting and list/grid layouts.
- Browse into any folder with a breadcrumb; search PDFs by name.
- Share, rename, delete and select several files; create folders.
- Reopen a PDF at the page where you stopped.
- Pick a local PDF with the system picker and display it with `pdfrx`.
- Open PDFs from Android “Open with” and Share actions.
- Handle cold-start and already-running intent delivery.
- Apply custom scrolling physics with a 2× speed multiplier while keeping the viewer configuration in one screen.

## Stack and architecture

Flutter / Dart (`^3.10.8`), `pdfrx`, `file_picker`, `permission_handler`, `shared_preferences`, `share_plus`, and Kotlin for Android intent handling. Dependency declarations are in [pubspec.yaml](pubspec.yaml).

```mermaid
flowchart LR
    Shell[AppShell bottom navigation] --> Home[HomeScreen folders + recent PDFs]
    Home --> Folder[FolderScreen]
    Home --> Viewer[PdfViewerScreen]
    Folder --> Viewer
    Scan[PdfScanService background isolate] --> Home
    Android[Android PDF intent] --> Bridge[Native activity]
    Bridge --> Channel[MethodChannel aifile/pdf]
    Channel --> Root[Root navigator]
    Root --> Viewer
    Viewer --> Render[pdfrx local file renderer]
```

`main.dart` creates the `FilesController`, shows `AppShell`, registers `openPdf` / `pdfError` callbacks and requests `getInitialPdf` after the first frame. A navigator key lets incoming intents open the viewer without relying on a screen's context. The channel retains the name `aifile/pdf`; this is the existing native contract.

## Setup

Install Flutter with a compatible Dart SDK, Android tooling, and an emulator or device.

```sh
git clone https://github.com/Abdul-Hadi-Jalil/PDF-Viewer.git
cd PDF-Viewer
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

This application has no server or API-key setup for PDF viewing. To list PDFs in every folder, Android 11+ asks the user to turn on "All files access" (`MANAGE_EXTERNAL_STORAGE`); Android 10 and below use `READ_EXTERNAL_STORAGE`. Without it, the picker and recently opened files still work. Google Play reviews apps that request "All files access". Android intent support is platform-specific. Other generated runners require independent validation, particularly where a browser cannot provide a normal local filesystem path.

## Code map

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | Bootstrap, navigation, intent channel |
| `lib/app/` | Bottom navigation shell, viewer routes, theme |
| `lib/controllers/files_controller.dart` | Files state: permission, scan, sort, selection, reading history |
| `lib/models/` | File, folder, scan result and history data |
| `lib/services/` | Permission, folder scan, reading history, file actions |
| `lib/screens/` | Home, folder, search, coming soon, PDF viewer |
| `lib/widgets/files/` | Parts of the Files screen (cards, grid, list, thumbnails, menus) |
| `lib/widgets/common/` | Shared widgets |
| `lib/widgets/fast_pdf_scroll_physics.dart` | Scrolling customization |
| `android/app/src/main/` | Android activity and manifest |
| `test/` | Unit and widget tests |
| `docs/` | Project status, context and feature plans |

## Verification

```sh
flutter analyze
flutter test
flutter build apk --debug
```

Manually verify storage permission (allow, deny, return from settings), folder browsing, Continue reading, file actions, picker cancellation, PDF rendering, scrolling, cold/hot “Open with,” Share, and unreadable files. These are verification instructions, not a claim that every platform has passed.

For startup crash investigation and device-log commands, see the [Android debugging guide](ANDROID_CRASH_DEBUGGING.md).
