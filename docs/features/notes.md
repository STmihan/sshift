# Notes

## Storage

- `notes` is always plain text. Older builds, the day popover and backups of older builds use only it.
- `notes_format` (nullable, schema v8) is Quill Delta JSON with the same text. It is `null` when nothing is formatted.
- The format is used only when its text equals `notes` (`validNotesFormat`, outer whitespace is ignored). An older build can
  edit `notes` and leave the format behind; such a format is dropped on reading, and so is a malformed one.
- Only `bold`, `italic`, `underline`, `strike`, `header` 1 and 2, and `list` are read (`parseNotesFormat`). A format
  with an embed counts as malformed.

List markers are not part of the text, so the popover shows list items without them.
