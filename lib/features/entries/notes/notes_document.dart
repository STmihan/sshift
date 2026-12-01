import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/utils/notes_format.dart';
import 'notes_content.dart';

Document documentFromNotes(NotesContent content) {
  final operations = parseNotesFormat(validNotesFormat(content.format, notes: content.notes));

  if (operations == null) {
    return Document.fromJson([
      {'insert': '${content.notes.trim()}\n'},
    ]);
  }

  return Document.fromJson([
    for (final operation in operations)
      {
        'insert': operation.text,
        if (operation.attributes.isNotEmpty) 'attributes': operation.attributes,
      },
    if (!operations.last.text.endsWith('\n')) {'insert': '\n'},
  ]);
}

NotesContent notesFromDocument(Document document) {
  final json = [
    for (final operation in document.toDelta().toList())
      if (operation.data case final String text)
        {
          'insert': text,
          if (operation.attributes != null) 'attributes': operation.attributes,
        },
  ];
  final notes = json.map((operation) => operation['insert']! as String).join().trim();

  return (notes: notes, format: validNotesFormat(jsonEncode(json), notes: notes));
}
