# PDF app design, Phase 2

- **Status:** In progress. Part A done in code (needs a phone check); Parts B and C not started
- **Date:** 2026-12-25
- **Follows:** [Phase 1 plan](2026-12-24-pdf-app-design.md) (PR #8, not merged yet)
- **Design:** [docs/plans/assets/pdf-app-design/](assets/pdf-app-design/), screens `Edit`, `Sign`, `Scan` and `Tools`

## 1. The request

The user's message, word for word (2026-12-25):

> start phase 2 of the design

Reply on 2026-12-25 to the two questions ("Should I start Part A now on a new branch, feature/pdf-app-design-phase-2, with the image package?" and "Does your organisation qualify for Syncfusion's free community licence? If it doesn't, I'll plan Part C without Syncfusion."), word for word:

> yes to both

So:

- Part A starts now on `feature/pdf-app-design-phase-2`, with the `image` package.
- The user's organisation qualifies for the Syncfusion community licence, so Part C uses `syncfusion_flutter_pdf`.
- All other open questions use their defaults.

From the Phase 1 plan, Phase 2 covers everything that Phase 1 left marked "Soon":

- **Scan**, from the Scan tab.
- **Mark up** and **Sign**, from the file actions sheet and the Tools tiles.
- **Compress**, from the Tools tile and the Select bar.
- The Tools tab's remaining small tools:
  - **Add and change:** Annotate, Fill form, Add text, Watermark.
  - **Convert:** To Word, To images, Read scans.
  - **Protect:** Lock, Unlock, Redact, Remove data.

## 2. What the design shows

| Screen | Contents |
|---|---|
| **Scan** (`Scan.dc.html`) | Full-screen camera: close and flash buttons, the hint "Page found, hold still", scan types (Document, Receipt, ID card, Book), a shutter button, a page count ("2 pages") and Save |
| **Mark up** (`Edit.dc.html`) | Page with marks on it. Header: Close, "Mark up", Undo, Redo, Save. Tool bar: Highlight, Pen, Text, Note, Erase. Colour row: Yellow `#FFE04A`, Green `#9BE38B`, Blue `#A9C2FF`, Pink `#FFB3CF`, labelled "Highlight colour" (or "Erase marks") |
| **Sign** (`Sign.dc.html`) | "Sign", "Lease agreement, page 12 of 12", Finish. The page with a signature placed on it. "Your signatures": two saved signatures (full and short), and Draw, Type, Photo to make a new one |
| **Tools** (`Tools.dc.html`) | Already built in Phase 1. Phase 2 turns the "Soon" tools into working ones |

## 3. What can be built, and how

The library we already use, `pdfrx`, can render pages, build pages from JPEG images, and copy and reorder pages. It **cannot write marks, text, signatures or passwords into an existing page**. Its PDFium engine can, but pdfrx doesn't expose those functions. Each tool therefore falls into one of four groups:

### A. No new library except `image` (for JPEG encoding)

| Tool | How |
|---|---|
| **To images** | Render each page with pdfrx and save PNG files in `Pictures/<file name>/`. Encoded with `dart:ui`, so no package is needed |
| **Compress** | Render each page as a JPEG at a lower resolution and build a new PDF from those images with `createFromJpegData`. Three levels: Small, Medium, Best quality. **This turns text into pictures**, so it can no longer be selected or searched. The screen says so before you start, shows the old and new sizes, and keeps the new file only if it is smaller. It is saved as a copy ("Name (smaller).pdf"); the original stays |
| **Redact** | Pick a page, draw black boxes, and save. Each page you redact is turned into a picture, so the hidden text is really gone; the other pages are kept as they are. Saved as a copy ("Name (redacted).pdf") |
| **Remove data** | Copy all pages into a new document with pdfrx (`createNew` and the `pages` setter), which leaves out the title, author and other document details. Saved over the original after asking. *To check on a phone that the details are really gone.* |

`dart:ui` can only encode PNG, and `createFromJpegData` needs JPEG. That is why Compress and Redact need the `image` package (pure Dart, MIT licence).

### B. Scanning: Google ML Kit (Android only, on the phone, free)

| Tool | Package | How |
|---|---|---|
| **Scan** | `google_mlkit_document_scanner` | Opens Google's own scanner screen, which finds page edges, crops, offers filters, and takes several pages. It gives back JPEGs, which we turn into a PDF with `imagesToPdf` (from Phase 1). Then we show the "finished" screen. No camera permission is needed, because Google Play services runs the camera |
| **Read scans** (OCR) | `google_mlkit_text_recognition` | Renders each page, reads its text on the phone, and stores the text in the search index, so Search finds words in scanned PDFs. There's also a "Copy text" screen. Writing the text *into* the PDF (as an invisible layer) needs group C, so it is left for later |

**The catch:** ML Kit's scanner uses Google's screen, not ours. We can't add the design's scan types (Document, Receipt, ID card, Book), the flash button or the "hold still" hint to it. Building our own camera screen with edge detection would need `camera` plus an image-processing library such as OpenCV. That is a large job with worse results. **Default: use Google's scanner screen.** The Scan tab gets the design's look *around* it: a start button, recent scans, and the "finished" screen.

### C. Changing pages in place: `syncfusion_flutter_pdf`

No free Dart library edits existing PDFs well. `syncfusion_flutter_pdf` can open an existing PDF and add the following, then save it:

- ink (pen) and highlight annotations;
- text, sticky notes, and images (signatures);
- watermarks;
- filled-in form fields;
- password protection (AES), and opening a protected file with its password.

| Tool | How |
|---|---|
| **Mark up** / **Annotate** | Highlight, Pen, Text, Note and Erase, in the four design colours, with undo and redo. Marks are saved as real PDF annotations, so other apps can show and edit them. The page text stays selectable |
| **Add text** | The Mark up screen, opened on its Text tool |
| **Sign** | Make a signature by drawing it, typing it (in a script font) or from a photo. Up to 2 are saved (full and short), as PNGs in the app's own storage. Place it on a page, drag and resize it, then Finish. It is drawn as an image on the page |
| **Watermark** | Text such as "DRAFT" or "COPY", with a size, angle and see-through level, on every page |
| **Fill form** | Lists the file's form fields and lets you fill them in. Files without fields get a message saying so |
| **Lock** / **Unlock** | Lock: set a password (AES-256). Unlock: enter the password, and the file is saved without it. The reader also asks for the password when a locked PDF is opened |

**Licence: this needs your decision.** Syncfusion's library is commercial. It is free under their **community licence** only for organisations with under US$1 million a year in revenue and at most 5 developers (their pages differ on whether it is under 5 or 5 or fewer) and 10 employees. Everyone else needs a paid licence. See the [licence page](https://pub.dev/packages/syncfusion_flutter_pdf/license) and the [Flutter PDF library page](https://www.syncfusion.com/document-processing/pdf-framework/flutter).

**Alternative without Syncfusion:** write our own bindings to the PDFium engine that pdfrx already ships with, using `dart:ffi`. That covers ink, highlight, text, notes, images and saving. It is free, but much more work, and it **cannot add or remove passwords**, so Lock and Unlock would stay "Soon".

### D. Not possible offline

| Tool | Why | Default |
|---|---|---|
| **To Word** | No library turns PDF into Word on the phone. It needs an online service (paid, and the file leaves the phone) | Stays "Soon". It could get its own plan later if you choose a service |

## 4. Order of work

Phase 2 is large, so it is built in three parts. Each part ends with analyze, tests and a working build, and can be its own PR.

1. **Part A**: To images, Compress, Redact, Remove data. Needs `image`.
2. **Part B**: Scan and Read scans. Needs the two ML Kit packages.
3. **Part C**: Mark up, Add text, Sign, Watermark, Fill form, Lock and Unlock. Needs `syncfusion_flutter_pdf`, or our own PDFium bindings, depending on your answer.

## 5. New and changed files

```text
lib/
├── app/
│   └── app_shell.dart                    # (changed) Scan tab → ScanScreen
├── models/
│   ├── page_mark.dart                    # NEW  one mark: tool, colour, points / rect, text   (C)
│   └── saved_signature.dart              # NEW  id, kind (full / short), image path            (C)
├── services/
│   ├── pdf_raster_service.dart           # NEW  render pages → PNG / JPEG; compress; redact   (A)
│   ├── pdf_metadata_service.dart         # NEW  remove document details                       (A)
│   ├── scan_service.dart                 # NEW  ML Kit scanner → JPEG paths                   (B)
│   ├── ocr_service.dart                  # NEW  ML Kit text recognition per page              (B)
│   ├── pdf_annotate_service.dart         # NEW  write marks, text, signature, watermark, form (C)
│   ├── pdf_security_service.dart         # NEW  lock / unlock                                 (C)
│   └── signature_store_service.dart      # NEW  saved signatures (app storage + prefs)        (C)
├── controllers/
│   ├── markup_controller.dart            # NEW  tool, colour, marks per page, undo / redo     (C)
│   └── sign_controller.dart              # NEW  chosen signature, position, size              (C)
├── screens/
│   ├── scan_screen.dart                  # NEW  Scan tab                                      (B)
│   ├── compress_screen.dart              # NEW  level, warning, before / after size           (A)
│   ├── redact_screen.dart                # NEW  draw black boxes on a page                    (A)
│   ├── ocr_text_screen.dart              # NEW  read text, copy                               (B)
│   ├── markup_screen.dart                # NEW  the Edit design                               (C)
│   ├── sign_screen.dart                  # NEW  the Sign design                               (C)
│   ├── signature_pad_screen.dart         # NEW  Draw / Type / Photo                           (C)
│   ├── watermark_screen.dart             # NEW                                                (C)
│   ├── fill_form_screen.dart             # NEW                                                (C)
│   ├── tools_screen.dart                 # (changed) tools become working, one part at a time
│   ├── select_files_screen.dart          # (changed) Compress works                           (A)
│   └── pdf_viewer_screen.dart            # (changed) asks for the password of locked files    (C)
└── widgets/
    ├── files/file_actions_sheet.dart     # (changed) Mark up, Sign, Compress, Lock work
    ├── markup/                           # NEW  markup_toolbar, colour_row, mark_painter       (C)
    ├── sign/                             # NEW  signature_card, placed_signature               (C)
    ├── scan/                             # NEW  scan_start_card, recent_scans                  (B)
    └── common/password_dialog.dart       # NEW                                                (C)
test/   tests for each new controller and service (fake engines), plus widget tests per screen
android/app/build.gradle(.kts)            # (changed if ML Kit needs a higher minSdk)          (B)
```

## 6. Flow

Nothing changes in `main.dart`. It still creates `FilesController` and shows `AppShell`, and Android "Open with" still goes to the Reader.

1. `main.dart` → `AppShell`.
2. **Scan tab** → `ScanScreen` → Google's scanner → JPEG pages → `imagesToPdf` → `FileCreatedScreen`.
3. **Tools tab** → pick a file → the screen for that tool → a new or changed file → `FileCreatedScreen`, or back to the Reader.
4. **File actions sheet** (⋮) → Mark up, Sign, Compress or Lock → the same screens.
5. **Reader** → a locked file asks for its password first.

```mermaid
flowchart TD
    M[main.dart] --> S[AppShell]
    S --> SC[ScanScreen] -- Scan --> G[Google scanner] --> J[JPEG pages] --> I2P[imagesToPdf] --> D[FileCreatedScreen]
    S --> T[ToolsScreen]
    S --> H[HomeScreen] -- ⋮ --> FA[File actions sheet]

    T -- Compress --> CP[CompressScreen] --> D
    FA -- Compress --> CP
    T -- To images --> PNG[PNGs in Pictures] --> MSG[done message]
    T -- Redact --> RD[RedactScreen] --> D
    T -- Remove data --> RM[confirm → saved over the file]
    T -- Read scans --> OCR[OcrTextScreen] --> IDX[search index]

    T -- Annotate / Add text --> MU[MarkupScreen]
    FA -- Mark up --> MU
    T -- Sign --> SG[SignScreen]
    FA -- Sign --> SG
    SG --> PAD[SignaturePadScreen]
    T -- Watermark --> WM[WatermarkScreen] --> D
    T -- Fill form --> FF[FillFormScreen]
    T -- Lock / Unlock --> PW[PasswordDialog]
    FA -- Lock --> PW
    MU & SG & FF & PW -- save --> R[Reader]

    A[Android Open with] --> R
    R -- locked file --> PW
```

## 7. Steps

| # | Step | Done when | ✓ |
|---|------|-----------|---|
| 1 | Branch `feature/pdf-app-design-phase-2`; add `image` | Builds | ✅ |
| 2 | `PdfRasterService`: render pages; To images | PNGs appear in `Pictures/<name>/` | ✅ |
| 3 | Compress screen (3 levels, warning, sizes); Select bar and file actions Compress | The smaller copy opens; the original is unchanged | ✅ |
| 4 | Redact screen | Text under the boxes can't be found by Search or copied | ✅ |
| 5 | Remove data | Details are gone (checked on a phone) | ✅ |
| 6 | Part A: tests, analyze, docs | All clean | ✅ |
| 7 | Add the ML Kit packages; `ScanService`; Scan tab screen | Scanning 3 pages gives a 3-page PDF | |
| 8 | `OcrService`; Read scans; scanned text in Search | Search finds a word in a scanned page | |
| 9 | Part B: tests, analyze, docs | All clean | |
| 10 | Add `syncfusion_flutter_pdf` (or PDFium bindings); `PdfAnnotateService` | Writes an ink mark that another PDF app shows | |
| 11 | Mark up screen (Highlight, Pen, Text, Note, Erase, colours, undo, redo, Save); Add text | Matches `Edit` | |
| 12 | Signatures (Draw / Type / Photo, 2 saved); Sign screen (place, move, resize, Finish) | Matches `Sign` | |
| 13 | Watermark, Fill form | Both make correct files | |
| 14 | Lock / Unlock; password prompt in the Reader | A locked file asks for its password here and in other apps | |
| 15 | Part C: tests, analyze, docs (status, context, README) | All clean | |

## 8. Testing

- **Unit tests:**
  - Compress level settings, and keeping the result only if it is smaller.
  - Redact box conversion from screen points to PDF points.
  - Markup controller: add marks, erase, undo and redo, colours.
  - Sign controller: placement and size limits.
  - Signature store.
  - Each service is tested against a fake engine.
- **Widget tests:** Scan, Compress, Redact, Mark up, Sign and Watermark screens.
- **On a phone only:** the ML Kit scanner and OCR, file writing, opening the results in another PDF app, and passwords. A checklist goes in `PROJECT_STATUS.md`.

## 9. Open questions (defaults used unless the user says otherwise)

1. **Library for Mark up, Sign, Watermark, Fill form, Lock (Part C):** ✅ *Answered 2026-12-25: Syncfusion, the organisation qualifies.* Default was **`syncfusion_flutter_pdf`, if your organisation qualifies for the free community licence** (see section 3C). If not, the alternative is our own PDFium bindings, which leave Lock and Unlock as "Soon".
2. **Scan screen:** default is **Google's ML Kit scanner screen**, with the design's look around it. The design's own camera screen, with scan types, flash and "hold still", would need `camera` plus OpenCV and much more work.
3. **Compress:** default is the **lossy method** (pages become pictures), with a clear warning, saved as a copy. Alternative: leave Compress as "Soon".
4. **Redact:** default is to **turn redacted pages into pictures**, so the hidden text is really removed, and save as a copy.
5. **To Word:** default is to **leave it as "Soon"** (it needs an online service).
6. **Read scans:** default is to **add the text to Search and a "Copy text" screen**, without writing it into the PDF (that comes with Part C).
7. **Where To images saves:** default is `Pictures/<file name>/`.
8. **Order:** default is **A, then B, then C**, each as its own PR. Part A needs only the `image` package, so it can start as soon as you approve.

## 10. Notes from building Part A (2026-12-25)

- **To images** encodes PNGs with the `image` package in a background isolate, not with `dart:ui` as planned. That keeps the UI thread free, as `CLAUDE.md` asks.
- **The Part A flows live in `lib/app/file_tools.dart`** (To images, Remove data), so the Tools tab and the file menu share them. Compress and Redact have their own screens.
- **Compress** can also be started from the Select bar for several files at once. Each file gets its own "(smaller)" copy, and files that wouldn't shrink by at least 5 % are skipped.
- **Redact** draws boxes on one page at a time, with previous and next buttons and undo. Leaving with unsaved boxes asks first.
- **New files:**
  - `services/pdf_raster_service.dart`
  - `controllers/redact_controller.dart`
  - `screens/compress_screen.dart` and `screens/redact_screen.dart`
  - `widgets/compress/compress_option_tile.dart` and `widgets/redact/redact_page_view.dart`
  - `widgets/common/notice_card.dart`
- **Not made:** `pdf_metadata_service.dart`. Remove data is a single method, `PdfEditService.removeDetails`.
- **The progress dialog now shows live text** ("Page 3 of 12").

