<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.png">
    <img src="docs/logo-light.png" alt="Gravity" width="520">
  </picture>
</p>

<p align="center">A lightweight PDF viewer with form filling and basic editing/concat tools for Windows and macOS.</p>

<p align="center">
  <img alt="Version 1.0.0" src="docs/badges/version.svg" height="20">
  <a href="LICENSE"><img alt="License: MIT" src="docs/badges/license.svg" height="20"></a>
  <a href="#windows"><img alt="Windows 10 | 11" src="docs/badges/windows.svg" height="20"></a>
  <a href="#macos"><img alt="macOS 12+: source build" src="docs/badges/macos.svg" height="20"></a>
</p>

Read PDFs, fill existing form fields, and rearrange, combine, cut, copy and paste pages between documents without the runaway memory leaks and productivity-destroying performance issues caused by Adobe software. On Windows, search a document with a results list, export pages to images or text, and assemble images into a PDF. The Windows app uses the bundled PDF engine; the native macOS app uses Apple's PDFKit.

- Windows: a small executable plus `pdfium.dll`, running on .NET Framework 4.8. No installer required.
- Windows rendering happens in tiles on a background thread, so scrolling and zooming never wait on the page.
- macOS: a native app for Apple Silicon and Intel, built with Xcode Command Line Tools. See [macOS](#macos) for coverage and build instructions.

<p align="center">
  <a href="docs/readme-reading-framed.png"><img src="docs/readme-reading-framed.png" alt="Gravity screenshot showing the modern, performant interface." width="1200"></a>
</p>
<p align="center"><sub>Gravity for Windows displaying The Flying Graysons poster.</sub></p>

<table>
  <tr>
    <td align="center" width="33%"><a href="docs/readme-organize-framed.png"><img src="docs/readme-organize-framed.png" alt="Windows page organizer showing six programme pages, with two selected for page actions" width="400"></a><br><strong>Organize pages</strong></td>
    <td align="center" width="33%"><a href="docs/readme-search-framed.png"><img src="docs/readme-search-framed.png" alt="Windows document search showing four matches for trapeze, page snippets, and a highlighted result" width="400"></a><br><strong>Search documents</strong></td>
    <td align="center" width="33%"><a href="docs/readme-forms-framed.png"><img src="docs/readme-forms-framed.png" alt="Rounded Windows PDF form dialog with guest name, performance, seats, and a checked programme option" width="400"></a><br><strong>Fill PDF forms</strong></td>
  </tr>
</table>

<details>
  <summary>Application menus</summary>
  <p><img src="docs/readme-menus-framed.png" alt="Windows application menus with the three-dot toggle directly after Help and Pages selected in the sidebar" width="1200"></p>
</details>

<details>
  <summary>Native macOS screenshots</summary>
  <p>Gravity for macOS displaying a generated Field notes document.</p>
  <p><a href="docs/readme-mac-reading-framed.png"><img src="docs/readme-mac-reading-framed.png" alt="Native macOS reader with Pages selected on the left" width="1200"></a></p>
  <table>
    <tr>
      <td width="50%"><img src="docs/readme-mac-home-framed.png" alt="macOS Home with Open PDF and Combine PDFs" width="600"><br><strong>Home</strong></td>
      <td width="50%"><img src="docs/readme-mac-organizing-framed.png" alt="macOS page organizer with two selected pages" width="600"><br><strong>Organize pages</strong></td>
    </tr>
    <tr>
      <td><img src="docs/readme-mac-text-editor-framed.png" alt="Native Add Text sheet with font, size, and position controls" width="600"><br><strong>Add text</strong></td>
      <td><img src="docs/readme-mac-organizing-narrow-framed.png" alt="macOS organizer with controls arranged for a narrow window" width="600"><br><strong>Narrow window</strong></td>
    </tr>
    <tr>
      <td><img src="docs/readme-mac-menus-framed.png" alt="Expanded document menus with the ellipsis beside the Gravity menu" width="600"><br><strong>Document menus</strong></td>
      <td><img src="docs/readme-mac-home-menus-framed.png" alt="Expanded Home menus with the ellipsis beside the Gravity menu" width="600"><br><strong>Home menus</strong></td>
    </tr>
  </table>
  <p><img src="docs/readme-mac-pages-framed.png" alt="Page thumbnails beside the macOS document reader" width="1200"></p>
</details>

## Features

The following reading and page-organizing controls describe the Windows app. macOS coverage is listed below.

The Windows interface uses a **Read / Organize** switch and a shared **Pages / Outline** sidebar. Click the **Gravity logo** or the **…** button beside **Open** to fade the command row into labeled **File / Edit / View / Go / Pages / Help** menus. Click the logo again or the dots after Help to restore Open and the document controls. The row stays in place, and Windows animation preferences are respected. F10, menu access keys, the command palette, and keyboard shortcuts remain available. Primary controls use rounded targets, with page-specific commands above the document and save state below it. Drag any outer window edge or corner to resize.

**Reading**
- Continuous scrolling, or one page (or spread) at a time. Single, facing, and book (cover alone) layouts.
- Fit page, fit width, actual size, and free zoom (Ctrl+wheel zooms around the mouse pointer).
- View rotation that never changes the file.
- Bookmarks sidebar, clickable internal links, and web/e-mail links (other link types are blocked).
- Find text with match counts, page numbers, snippets, optional match case, and next/previous navigation. Search runs in the background and can be cancelled. The results panel stays usable at the minimum window size.
- **Command Palette** (`Ctrl+Shift+P`): search the menu commands, see their current shortcuts, and run an available action.
- Select text by dragging across it, then copy it.
- Back/forward history for jumps from links, bookmarks and Go to page.
- Tabs for multiple documents. Opening a PDF from Explorer while Gravity is running adds a tab to the existing window.
- Full screen (F11) and presentation mode (F5).
- Remembers each file's page, zoom and layout. Recent files appear on the start page.
- Reloads automatically when the file changes on disk (unless it has unsaved edits).
- Printing defaults to one-sided. Page 1 is the first thumbnail, and ranges print in document order.

**Editing pages**
- The **Pages** tab keeps thumbnails and page actions in the left sidebar beside the reading view. Toggle it with Ctrl+Shift+E; the sidebar's width, visibility, and last tab are remembered.
- Click a thumbnail to navigate, or select multiple thumbnails to edit pages while keeping the document visible. Press Ctrl+E or click **Organize** for the full thumbnail grid.
- Thumbnail grid. Click, Ctrl+click, Shift+click, or drag a box to select pages.
- Drag pages to reorder them. Dragging near the top or bottom edge scrolls.
- Cut, copy and paste pages, within one PDF or between tabs.
- Delete, duplicate, and rotate pages. Rotation is saved into the file.
- Insert a blank page, pages from other PDFs, or images. Drop PDFs or images onto the grid at the spot you want; use separate drops for the two file types.
- **Combine PDFs** (File menu or start page): pick and order files, then get one new document.
- **Extract** pages to a new tab, or **Save Selected Pages As** a new PDF.
- Undo/redo (up to 300 steps), even after saving.
- Page commands also work in the reading view on the current page (Pages menu or right-click).

Nothing is written until you save. Windows writes and flushes a temporary file in the destination folder, then replaces the original. If replacement fails, Gravity reports the failure and keeps your edits open; it never falls back to copying over the original. Close applications using the destination and retry, or choose another file with **Save As**. Filesystem and hardware failures still depend on the storage device's guarantees. When the pages still come from the original file, Gravity edits that file's own page tree to retain its bookmarks, metadata and form fields. Imported documents' bookmarks are not merged. An unchanged document is saved byte-for-byte.

### Find and export on Windows

Press **Ctrl+F**, type text, then select a result or use **Enter/F3** and **Shift+Enter/Shift+F3** to move through matches. **Escape** closes the results. Editing the document or changing the query invalidates old results. Searches count all matches and display the first 10,000; refine the query when that limit is reached. Scanned images without a text layer require OCR, which is not included.

Choose **File → Export Pages** for all pages, the current page, the organizer selection, or a range such as `1, 3-5, 8`. Ranges can run backwards and repeated pages are exported once.

- **PNG/JPEG:** choose 72–600 dpi and a destination folder. The output includes current page edits, saved page rotations, visible annotations and form appearances. Temporary view rotation is excluded. Filenames include the document name and page number; a numeric suffix prevents overwriting existing images. Individual images are limited to 40 million pixels and 32,767 pixels per side. Cancellation keeps completed images and removes the incomplete temporary output.
- **Text:** saves UTF-8 with page separators in the selected order. PDF text extraction can differ from visual reading order, especially with columns. Cancelling preserves an existing destination file.

### Create a PDF from images on Windows

Choose **File → Create PDF from Images**, or **Pages → Insert Images** for the open document. Add or drop **PNG, JPEG, or BMP** files, order them with **Move up/Move down**, and choose Letter, A4, or image-size pages. Fixed paper sizes support landscape orientation; margins range from 0 to 2 inches. Image-size pages use 96 dpi for their dimensions.

Each image becomes one page, fitted without cropping. Camera orientation is respected and transparent areas appear white. Imports are limited to 40 million pixels per image. The new document opens in the organizer, where you can reorder and rotate pages before saving with **Ctrl+S**. Inserting images into an existing PDF is one undoable operation. Conversion is cancellable and does not create a partial document.

### Basic text editing on Windows

Choose **Edit → Edit Text** (`Ctrl+Shift+T`), or **Edit Text** from the reading view's right-click menu. Select a text section in the dialog; the original-page preview highlights its location. Selecting text in the reader first preselects its section. Edit one or more sections, then choose **Apply**. Clear a section's text to remove it. Changes support Undo/Redo and are written only when you **Save** or **Save As**.

Edits keep the existing font, size, color and position. Each section accepts one line; longer replacements can overlap nearby content. There is no paragraph reflow, OCR, new-text insertion, or editing inside grouped artwork. PDFs may split a sentence into several sections. Fonts embedded with only some characters may reject replacements; Gravity keeps the original document when replacement text cannot be preserved. PDF editing restrictions are respected. Use **Fill Form** for interactive form fields.

### Form filling

Click an existing field, or choose **Edit → Fill Form** (`Ctrl+Shift+F` on Windows, `Command+Shift+F` on macOS). Fill text, multiline text, checkboxes, radio buttons, and choice fields. Windows also supports lists with multiple selections.

Apply changes, then **Save** or **Save As** to write them into the PDF. Form edits support undo/redo, and read-only fields stay read-only. Filled fields remain interactive when reopened. Scanned pages without interactive fields need OCR or a separate annotation editor.

JavaScript calculations, submission buttons, XFA forms, and digital signing are not supported. Editing a signed PDF can invalidate its signature.

## Keyboard shortcuts

| | |
|---|---|
| Next / previous page | N, P, Page Down, Page Up |
| Scroll | arrows, J K H L, Space / Shift+Space |
| First / last page | Home, End |
| Go to page | Ctrl+G or G |
| Back / forward | Alt+Left, Alt+Right |
| Find | Ctrl+F or /, then F3 / Shift+F3 |
| Command palette | Ctrl+Shift+P |
| Fill form fields on this page | Ctrl+Shift+F, or click a field |
| Edit existing page text (Windows) | Ctrl+Shift+T |
| Zoom | + and -, Ctrl+wheel |
| Fit page / actual size / fit width | Ctrl+0, Ctrl+1, Ctrl+2 |
| Toggle fit page and fit width | Z |
| Single / facing / book | Ctrl+6, Ctrl+7, Ctrl+8 |
| Continuous on/off | C |
| Rotate view | [ and ] |
| Show / hide sidebar | F12 |
| Full screen / presentation | F11 / F5 or Ctrl+L |
| Show / hide Pages panel | Ctrl+Shift+E |
| Full page organizer | Ctrl+E |
| Cut / copy / paste pages | Ctrl+X, Ctrl+C, Ctrl+V (Ctrl+Shift+V pastes before) |
| Delete / duplicate pages | Delete, Ctrl+D |
| Rotate pages | Ctrl+[ and Ctrl+] (also [ and ] with thumbnails focused) |
| Move pages earlier / later | Alt+Up, Alt+Down (thumbnails focused) |
| Undo / redo | Ctrl+Z, Ctrl+Y |
| Open / save / save as / print | Ctrl+O, Ctrl+S, Ctrl+Shift+S, Ctrl+P |
| Next / previous tab, tab 1-9, close tab | Ctrl+Tab, Ctrl+Shift+Tab, Alt+1...9, Ctrl+W |
| Reload from disk | R |

Press F1 in the app for the complete list.

## Using it

Clone the source, then follow the build instructions for your platform:

```sh
git clone https://github.com/petehottelet/gravity.git
cd gravity
```

### Windows

On Windows 10 or 11 with .NET Framework 4.8, build and run from PowerShell:

```powershell
.\build.ps1
.\bin\Gravity.exe
```

The `bin` folder is the whole app. Copy `Gravity.exe`, `pdfium.dll`, `GravityPdf.ico` and the `licenses` folder anywhere and run it.

### Printing on Windows

Press **Ctrl+P** to print. Each job starts one-sided, even if the printer normally uses two sides. You can select two-sided printing in the printer preferences for that job. Gravity leaves the Windows default unchanged.

Page numbers follow the **Pages** sidebar, including unsaved edits. Enter **1** to print the first thumbnail or `2-4` to print pages 2, 3 and 4 in that order. **Current page** uses the page you're reading or the focused page in Organize. Printed labels inside the PDF can differ from thumbnail numbers. A printer's reverse-order or output-tray settings can affect the order of the physical stack.

### Install and make it the default PDF viewer

```powershell
.\tools\install.ps1
```

This installs Gravity for the current user. It needs no admin rights and does four things:
- copies the app to `%LOCALAPPDATA%\Programs\Gravity`
- registers it as a PDF handler
- adds a Start menu shortcut
- opens **Settings › Default apps › Gravity**

Windows only lets *you* change a default app, so finish there: click **Set default**, or choose Gravity for `.pdf`.

PDF files then show Gravity's document icon in Explorer:

<img src="assets/gravity-pdf-512.png" alt="Gravity PDF document icon" width="96">

After rebuilding, run the script again to update the installed copy. To remove everything, run `.\tools\install.ps1 -Uninstall`.

Settings and the recent-files list are stored in `%APPDATA%\Gravity\settings.txt`.

Choose **File → Icon Color…** to recolor the Gravity logo, app window icon, associated PDF file icon, and app accents. Use **Choose color…** for the Windows color picker, or enter any 6-digit RGB hex value, such as `#E63946`; 3-digit shorthand and values without `#` also work. The dialog previews both icons before you apply. Buttons, colored icons, links, hover states, and selections use matching shades with readable text. **Reset to blue** restores `#0B57D0` and the original blue accents.

The color is remembered across restarts and installer updates. For an installed copy, it also updates the Start menu shortcut and Gravity's PDF icon in Explorer without changing your default PDF app. Windows may keep an older icon for pinned shortcuts; unpin and pin them again if needed. The portable executable's embedded icon stays blue. This setting is currently available on Windows.

**Apply PDF icon** saves the selected color and registers Gravity's file icon. If PDFs currently use another app, it opens Windows Default Apps so you can choose Gravity for `.pdf`. Windows uses the default PDF handler's icon; choosing Gravity there replaces the other app's PDF icon.

Choose **File → File Associations…** to select **PDF, PNG, JPEG (.jpg or .jpeg), or BMP**, then **Choose default app…**. On Gravity's Windows Default Apps page, select the file extension and choose Gravity. On older Windows versions, use the Default Apps page's file-type list. The dialog refreshes its status when you return. Images opened from Explorer or File → Open become new, unsaved PDF documents at image size; the source images are unchanged. Save creates a PDF. Gravity only offers these supported formats and leaves default-app confirmation to Windows.

Command line: `Gravity.exe [file.pdf ...] [-page N] [--new-window]`

### macOS

Build on a Mac running macOS 12 or newer with Xcode Command Line Tools installed:

```sh
bash build-macos.sh --test
open bin/Gravity.app
```

This compiles `arm64` and `x86_64` into a universal app using system PDFKit. No PDF engine download, .NET, or third-party package is required. Copy `bin/Gravity.app` to Applications if desired. Use **File → File Associations…** to see the current PDF viewer and explicitly choose Gravity as the default. The bundle includes separate app and PDF document icons.

The native app opens to **Home**, with Open PDF, Combine PDFs, recent documents, and PDF file drops. Closing the last document returns to Home. The document workspace uses the same hierarchy as Windows, with a **Read / Organize** switch, a **Pages / Outline** sidebar, and a header showing the filename, page count, and save state. Compact toolbars, native Mac window controls, document tabs, menus, system typography, and SF Symbols keep the workspace familiar on macOS. The ellipsis opens application menus within the command bar; native menus remain available.

**File → App Key Color…** changes the accent, selections, logo, and live Dock icon across open windows. The setting is saved locally, defaults to Gravity blue, and adapts control colors for readable contrast.

**Read** includes continuous scrolling, page-number navigation, zoom presets and Fit Page, bookmark navigation, text selection, a collapsible Find bar, printing, and form filling. **Add Text** places editable text overlays with font, size, and position controls. Double-click added text to edit or delete it; this does not replace the original page text.

**Printing:** Gravity centers PDF pages on the sheet without automatically resizing them. For actual-size output, turn off **Paper Handling → Scale to Fit Paper Size** and use **100%** wherever a separate scale control is available. Choose the paper size loaded in the printer. Content outside the printer's printable area can be clipped at actual size, including on oversized pages. Use the print dialog's scaling controls when you want the document resized to fit.

**Organize** shows a thumbnail grid with multi-page selection and visible Rotate, Duplicate, Delete, and movement actions. Drag selected pages to reorder them in the grid or Pages sidebar. Actions wrap in smaller windows; the sidebar hides automatically below 700 points and can also be toggled manually. Double-click a thumbnail or press Return to read it. **More** and the **Pages** menu provide cut/copy/paste across documents, moving pages earlier/later, blank-page insertion, inserting PDFs, and extraction. Changes support undo/redo and standard save/close prompts.

The **File** menu also combines PDFs, creates a PDF from PNG/JPEG/TIFF/BMP/HEIC images in filename order, saves selected pages to a separate PDF, and exports selected or all pages as PNG, JPEG, or UTF-8 text. Image exports use a new folder and leave existing output untouched. Combined and image-created PDFs start unsaved, preserving their source files.

Use `Command+O/S/P` for open/save/print, `Command+Shift+S` for Save As, `Command+1/2` for Read/Organize, `Command+Control+S` to toggle the sidebar, `Command+F` to find, `Command+Shift+F` to fill forms, `Command+Shift+T` to add text, and `Command+Shift+H` for Home. Page cut/copy/paste uses `Command+Shift+X/C/V`; ordinary `Command+C` copies selected text in the reader or selected pages when the organizer has focus. Select pages with Command-click or Shift-click, or use Select all above the grid. `Option+Up/Down` moves selected pages earlier/later.

Undoing all changes returns the document to its clean state and preserves the restored PDF bytes. Redo and undo across saved checkpoints update the modified indicator through AppKit's undo manager.

The macOS app does not yet include Windows' command palette, search results panel, presentation mode, file watching, remembered reading positions, original page-text replacement, or form lists with multiple selections.

```sh
bash build-macos.sh --test --package
```

This writes `dist/Gravity-1.0.0-mac-universal.zip`. Local builds use an ad-hoc signature; they are not Developer ID signed or notarized for distribution.

For native regression tests and screenshots of generated sample documents, run `bash build-macos.sh --snapshots` on a Mac. This checks Home and document lifecycle, recent files, combining, image import/export, color persistence and contrast, explicit file association changes, text overlays, drag reordering, undo, search, save state, printing, and narrow layouts. Printing tests save temporary PDFs and measure their size and centering; they never send a job to a physical printer. Association tests use a fake system handler; color tests use isolated preferences. Captures are written to the ignored `output/mac-ui/` directory.

## Building

```powershell
.\build.ps1
```

This uses the C# compiler included with Windows (`%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe`). No SDK or Visual Studio is needed. Output goes to `bin\`.

```powershell
.\build.ps1 -Test
```

This builds and runs the offline engine and UI test suite.

The engine tests generate their own PDFs, then check:
- reordering, cutting and pasting across documents, and rotation
- combining, duplicates and blank pages
- undo/redo and saving over the open file
- byte-identical unchanged saves
- failed replacement and serialization preserving existing files, edits and undo
- search, bookmarks and links
- search counts, page ranges, PNG/JPEG export, UTF-8 text export and cancellation
- one-sided print defaults, current page, ranges, and reordered pages without sending a print job
- image-to-PDF conversion, paper sizes, margins, rotation and reopening
- tiled rendering
- form values, widget appearances, read-only fields, saving, and undo after saving
- rejection of broken files

The UI tests open the real window off-screen and drive it with Windows mouse and keyboard messages:
- first-show menu availability, requested-page rendering, navigation and forwarded launches
- opening the menus while a 4,096-page PDF with 64 MiB of images loads, then rendering its last page
- link clicks and history
- text selection
- zoom and layout keys
- drag-reordering in the organizer
- collapsing and expanding the Pages panel, navigation, multi-page actions, and keyboard focus
- cut in one tab and paste into another
- save, and reload when the file changes on disk
- presentation and full-screen modes
- opening form fields from the keyboard and by clicking, applying values, and canceling
- Find results, cancellation, stale query rejection and small-window controls
- command palette filtering, execution and disabled actions
- image insertion with undo and export range validation

The optional icon generator has a separate offline regression check, requiring Python and Pillow:

```powershell
python -m unittest discover -s tests -p "test_*.py"
```

```powershell
.\build.ps1 -Package
```

This also writes a portable zip to `dist\`.

`.github/workflows/checks.yml` builds and tests Windows and macOS. It has no release or upload step. The macOS build treats compiler warnings as errors and runs its PDFKit model and window-construction tests; Windows also runs `ruff check .` and the Python icon tests.

## How it's built

| File | Role |
|---|---|
| `src/Pdfium.cs` | P/Invoke bindings for the PDF engine (render, text, search, bookmarks, links, page import/move/delete, save) |
| `src/Model.cs` | `PdfSource` (a PDF loaded into memory, never modified), `PageRef` (one page plus rotation), and `EditDoc` (a tab's page list, undo, save) |
| `src/AtomicFile.cs` | Flushed temporary writes and safe replacement for saving and export |
| `src/DocumentSearch.cs`, `src/SearchPanel.cs` | Cancellable search and navigable match results |
| `src/DocumentExport.cs`, `src/ImageImport.cs` | Text/image export, page ranges, and image-to-PDF conversion |
| `src/FeatureDialogs.cs` | Command palette, export/import options, and cancellable job progress |
| `src/Renderer.cs` | Background tile renderer with a memory-bounded LRU bitmap cache |
| `src/DocView.cs` | Reading view: layout, zoom anchoring, tiles, selection, links, search |
| `src/OrganizerView.cs` | Thumbnail grid: selection, drag reordering, file drops |
| `src/MainForm.cs` | Window, menus, toolbar, tabs, page commands, save and print, file watching |
| `src/TabStrip.cs`, `src/HomeView.cs`, `src/Dialogs.cs`, `src/Settings.cs`, `src/Canvas.cs` | Supporting UI |
| `src/Program.cs` | Startup, single-instance handoff over a per-user named pipe |
| `src/PdfForms.cs`, `src/FormEditor.cs` | AcroForm field access, editing controls, and widget rendering |
| `macos/`, `build-macos.sh` | Native AppKit/PDFKit app, offline tests, and universal packaging |
| `tests/` | Engine and UI self-tests |
| `tools/make_brand.py`, `assets/` | Generates the app and PDF document icons from the G mark (`assets/g-mark.png`). Needs Python, Pillow and the Windows Segoe UI Bold font for the PDF label: `python tools/make_brand.py` |
| `src/Lockup.png`, `docs/logo-light.png`, `docs/logo-dark.png` | Finished logo artwork used by the app and README; no logo generation or wordmark font is needed |
| `tools/install.ps1` | Per-user install, PDF file association, Start menu shortcut |

Edits never touch the loaded PDFs. A tab is a list of page references, possibly from several files, so cut, paste, reorder and undo are instant list operations.

On Windows, applying form values creates an immutable document snapshot. The same history stores page edits and form edits, while the renderer draws widgets over page content. On macOS, PDFKit handles rendering and serialization, and AppKit handles document windows and safe saving.

Saving builds the real PDF with the bundled engine in four steps:
1. Load a fresh copy of the original file.
2. Delete the pages that are no longer used.
3. Import pages from other files with `FPDF_ImportPagesByIndex`.
4. Put everything in order with `FPDF_MovePages` and apply rotations.

## Limitations

- Reads PDF documents. Windows can convert PNG, JPEG and BMP images into PDF pages; macOS also accepts TIFF and HEIC. Other document formats are not supported.
- No OCR or general annotation editor. macOS can add and edit free-text overlays. Form filling is limited to existing AcroForm fields.
- Pages pasted in from *other* files don't bring those files' bookmarks along. The original document's bookmarks are kept.
- Windows printing sends each page as an image at up to 300 DPI, scaled to fit the paper. macOS uses PDFKit and preserves actual size by default.
- On Windows, Gravity starts reading the first PDF while it builds the menus and toolbars. It loads the interface fonts directly when possible. The window opens with its controls in place even when Windows needs to look up fonts. Large or remote files can take longer to open.

## License

Gravity's original source code is available under the [MIT License](LICENSE), including commercial use, modification, redistribution, and sale, provided the copyright and permission notice is retained.

The bundled Windows PDF engine and its components retain their own licenses. These permit commercial use subject to their notice and other license conditions; they are not relicensed under Gravity's MIT license. See [Third-party notices](THIRD_PARTY_NOTICES.md) for the component inventory and required acknowledgments. The build includes these notices and the full license texts in `bin/licenses/`.
