# Notes

Notes of shifts and events are edited on a full-screen editor that opens from the notes card of the sheet. The card shows
a formatted preview of up to eight lines. Leaving the editor, with the buttons or system back, puts the text into the draft;
the Save button of the sheet stores it.

## Storage

- `notes` is always plain text. Older builds, the day popover and backups of older builds use only it.
- `notes_format` (nullable, schema v8) is Quill Delta JSON with the same text. It is `null` when nothing is formatted.
- The format is used only when its text equals `notes` (`validNotesFormat`, outer whitespace is ignored). An older build can
  edit `notes` and leave the format behind; such a format is dropped on reading, and so is a malformed one.
- Only `bold`, `italic`, `underline`, `strike`, `header` 1 and 2, and `list` are read (`parseNotesFormat`). A format
  with an embed counts as malformed.

List markers are not part of the text, so the popover shows list items without them.

## Editor

`flutter_quill` is used only in `features/entries/notes/` and for its localization delegate in `app.dart`. The preview
(`notesSpan`) and the data layer do not depend on it. The toolbar wraps into several rows, so every button is visible.
`NotesEditorRoute` grows from the rectangle of the card; with system animations turned off it only fades.

`flutter_quill` adds about 1.5 MB to the arm64 release APK (measured 2026-12-01: 23.9 MB to 25.4 MB).
