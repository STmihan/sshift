import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/features/entries/notes/notes_content.dart';
import 'package:sshift/features/entries/notes/notes_document.dart';

void main() {
  NotesContent roundTrip(NotesContent content) {
    return notesFromDocument(documentFromNotes(content));
  }

  test('plain notes stay plain', () {
    expect(roundTrip((notes: '', format: null)), (notes: '', format: null));
    expect(roundTrip((notes: ' Call\nMasha\n', format: null)), (notes: 'Call\nMasha', format: null));
  });

  test('formatting survives any number of saves', () {
    final document = documentFromNotes((notes: 'Call Masha\nBuy milk', format: null))
      ..format(5, 5, Attribute.bold)
      ..format(12, 0, Attribute.ul);
    final first = notesFromDocument(document);
    final second = roundTrip(first);

    expect(first.notes, 'Call Masha\nBuy milk');
    expect(first.format, isNotNull);
    expect(second, first);
    expect(roundTrip(second), first);
    expect(
      documentFromNotes(second).toDelta().toJson(),
      contains(
        containsPair('attributes', {'bold': true}),
      ),
    );
  });

  test('format of other text is ignored', () {
    final formatted = notesFromDocument(
      documentFromNotes((notes: 'Call', format: null))..format(0, 4, Attribute.bold),
    );

    expect(roundTrip((notes: 'Call later', format: formatted.format)), (notes: 'Call later', format: null));
  });

  test('unknown attributes and a missing final line break do not break the document', () {
    final format = jsonEncode([
      {
        'insert': 'Call',
        'attributes': {'bold': true, 'color': '#ff0000', 'list': 7, 'header': 9},
      },
    ]);
    final document = documentFromNotes((notes: 'Call', format: format));

    expect(document.toPlainText(), 'Call\n');
    expect(document.toDelta().toJson().first, {
      'insert': 'Call',
      'attributes': {'bold': true},
    });
  });

  test('embeds are dropped and the rest of the text is kept', () {
    final document = documentFromNotes((notes: 'Call', format: null))
      ..format(0, 4, Attribute.italic)
      ..insert(4, BlockEmbed.image('x'));
    final content = notesFromDocument(document);

    expect(content.notes, startsWith('Call'));
    expect(content.notes.contains('￼'), isFalse);
    expect(content.format, isNotNull);
  });
}
