# Project status

_Last updated: 2026-12-25_

## Done

- Pick a PDF with the system file picker and view it (`pdfrx`).
- Open PDFs from Android "Open with" and "Share" (cold start and while running), via the `aifile/pdf` method channel.
- Faster scrolling in the viewer (`FastPdfScrollPhysics`, 2×).
- Fixed page render and shaking issues in the viewer.
- README with an architecture diagram and interface preview.
- Project files for working with Claude: `CLAUDE.md`, `docs/CONTEXT.md`, this file, `docs/plans/`.
- **Home screen redesign** ([plan](plans/2026-12-24-home-screen-redesign.md)), done in code:
  - "Files" header with New folder and Select buttons.
  - Continue reading card: last PDF, progress bar, "page of total", thumbnail. Reopens at the saved page.
  - Breadcrumb and 2-column grid of device folders that contain PDFs, with PDF counts. Tap a folder to browse inside, at any depth.
  - All PDFs on the phone, newest first. Sort sheet (newest, oldest, name, size), list/grid toggle, ⋮ menu (open, share, rename, delete, details).
  - Select mode (header button or long-press): share or delete several files.
  - Bottom navigation: Files, Search (search by name), Scan and Tools ("coming soon").
  - Storage permission: "All files access" on Android 11+, `READ_EXTERNAL_STORAGE` on 10 and below. Without it: a banner, the picker, and recently opened files.
  - The viewer has an app bar with the file name and "page / total", and saves reading progress.
  - Tests: 26 passing (formatters, history, folder scan, controller, home screen, intent channel). `flutter analyze` is clean.
- **"PDF Viewer App" design, Phase 1** ([plan](plans/2026-12-24-pdf-app-design.md)), done in code on `feature/pdf-app-design`:
  - New look everywhere: Hanken Grotesk font, design colours and sizes.
  - Files: sort button cycles Newest first, Name and Largest first; 3-column grid view; stars.
  - Select files screen: Merge, Share, Move, Delete (Compress shows "Soon").
  - File actions sheet: Star, Share, Copy, Move to folder, Rename, Organise pages, Details, Delete. Mark up, Sign, Compress and Lock show "Soon".
  - Reader: header with bookmark and share, page slider, Day / Sepia / Night, find in this PDF, bookmarks list, Pages → Organise.
  - Search: file names and the words inside every PDF, with chips (Everything, Inside text, File names) and snippets. Tapping a hit opens that page.
  - Organise pages: select, rotate, move up, duplicate, delete, undo, and save over the file after asking.
  - Merge: order, rename, add files, see the page ranges, merge, then the "finished" screen.
  - Tools: Merge, Split, Reorder, Rotate, Extract and From images (JPEG) work. The other tools show "Soon".
  - Tests: 52 passing (adds organise, merge, search, stars/bookmarks, move/delete, split ranges, unique names, reader themes, Tools and Search screens). `flutter analyze` is clean.

## In progress

| Feature | Plan | Status |
|---|---|---|
| Home screen redesign | [plans/2026-12-24-home-screen-redesign.md](plans/2026-12-24-home-screen-redesign.md) | Code done, pushed on `feature/home-screen-redesign`. Needs a check on a real Android phone |
| "PDF Viewer App" design (reader, search inside PDFs, select, organise, merge, tools) | [plans/2026-12-24-pdf-app-design.md](plans/2026-12-24-pdf-app-design.md) | Phase 1 done on `feature/pdf-app-design`, PR #8 open. Needs a check on a real Android phone |
| PDF app design, Phase 2 (scan, mark up, sign, compress, protect, convert) | [plans/2026-12-25-pdf-app-design-phase-2.md](plans/2026-12-25-pdf-app-design-phase-2.md) | Part A (To images, Compress, Redact, Remove data) done in code on `feature/pdf-app-design-phase-2`, not committed. Parts B (Scan, Read scans) and C (Mark up, Sign, Watermark, Fill form, Lock) next |

### To check on a phone (home screen redesign)

- [ ] Permission: allow and deny "All files access"; come back from settings and the list loads.
- [ ] Folders and PDF counts match the phone. Browse into folders and back with the breadcrumb.
- [ ] Thumbnails and page counts load while scrolling, and scrolling stays smooth with many PDFs.
- [ ] Continue reading: open a PDF, go to a page, go back; the card shows the page. Tap it and it opens there.
- [ ] "Open with" / "Share" from another app still opens the viewer.
- [ ] Rename, delete (asks first), share, new folder, select mode.
- [ ] Android 10 or older phone, if one is available.

### To check on a phone (PDF app design, Phase 1)

- [ ] The font and colours look like the design on a real screen; nothing overflows on a small phone.
- [ ] Merge 2–3 files: the new file has all pages in the right order and appears next to the first file.
- [ ] Organise pages: rotate, move, duplicate, delete, undo, save. Reopen the file and the changes are there.
- [ ] Split and Extract make correct files and leave the original unchanged.
- [ ] From images: pick several JPEGs and get one page per image, the right way up.
- [ ] Reader: Sepia and Night look right; the slider jumps to pages; find highlights matches; bookmarks persist.
- [ ] Search inside text: finds words in real PDFs, and stays usable with many files (reading progress shows).
- [ ] Move to folder and Copy work, and the moved file keeps its star and Continue reading.

### To check on a phone (Phase 2, Part A)

- [ ] To images: one PNG per page in `Pictures/<file name>/`, sharp enough to read.
- [ ] Compress: each level makes a smaller copy that opens. A file that is already small is skipped with a message. The original is unchanged.
- [ ] Redact: boxes land exactly where they were drawn. The redacted copy has no text under the boxes (Search can't find it, and it can't be copied in another app). Other pages are unchanged.
- [ ] Remove data: the title and author are gone (check the file's properties in another PDF app).
- [ ] Long files (100+ pages) don't run out of memory, and the progress text updates.

## Next / ideas

- PDF app design Phase 2: Scan, Mark up, Sign, Compress, Lock / Unlock, To Word, To images, Read scans (OCR). Each needs a new package and its own plan.
- Keep the search-inside-PDFs index on disk (needs `path_provider`).

- Show the scan result faster on the next launch (cache it on disk).

## Known issues / notes

- Google Play only allows `MANAGE_EXTERNAL_STORAGE` for some kinds of apps and asks for a declaration (see the plan).
- PDFs from "Share" or "Open with" with `content://` URIs are copied to the app cache by `MainActivity.kt`. They show in Continue reading only while that copy exists.
- Folders with no PDFs are not shown, except ones the user created during this session.
