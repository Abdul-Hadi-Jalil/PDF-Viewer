# Project status

_Last updated: 2026-12-24_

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

## In progress

| Feature | Plan | Status |
|---|---|---|
| Home screen redesign | [plans/2026-12-24-home-screen-redesign.md](plans/2026-12-24-home-screen-redesign.md) | Code done. Needs a check on a real Android phone |

### To check on a phone (home screen redesign)

- [ ] Permission: allow and deny "All files access"; come back from settings and the list loads.
- [ ] Folders and PDF counts match the phone. Browse into folders and back with the breadcrumb.
- [ ] Thumbnails and page counts load while scrolling, and scrolling stays smooth with many PDFs.
- [ ] Continue reading: open a PDF, go to a page, go back; the card shows the page. Tap it and it opens there.
- [ ] "Open with" / "Share" from another app still opens the viewer.
- [ ] Rename, delete (asks first), share, new folder, select mode.
- [ ] Android 10 or older phone, if one is available.

## Next / ideas

- Scan tab (camera to PDF): needs its own plan.
- Tools tab (merge, split, compress, ...): needs its own plan.
- Show the scan result faster on the next launch (cache it on disk).

## Known issues / notes

- Google Play only allows `MANAGE_EXTERNAL_STORAGE` for some kinds of apps and asks for a declaration (see the plan).
- PDFs from "Share" or "Open with" with `content://` URIs are copied to the app cache by `MainActivity.kt`. They show in Continue reading only while that copy exists.
- Folders with no PDFs are not shown, except ones the user created during this session.
