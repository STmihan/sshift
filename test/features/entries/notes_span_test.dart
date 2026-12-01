import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/features/entries/notes/notes_span.dart';

const _style = TextStyle(fontSize: 10);

void main() {
  TextStyle styleOf(TextSpan span, String text) {
    TextStyle? found;

    span.visitChildren((child) {
      if (child is TextSpan && child.text == text) {
        found = child.style;

        return false;
      }

      return true;
    });

    return found!;
  }

  String glyph(IconData icon) {
    return String.fromCharCode(icon.codePoint);
  }

  test('notes without a valid format are plain text', () {
    expect(notesSpan(' Call\n', null, _style).toPlainText(), 'Call');
    expect(notesSpan('Call', 'broken', _style).toPlainText(), 'Call');
  });

  test('inline formatting is applied', () {
    final format = jsonEncode([
      {
        'insert': 'b',
        'attributes': {'bold': true},
      },
      {
        'insert': 'i',
        'attributes': {'italic': true},
      },
      {
        'insert': 'u',
        'attributes': {'underline': true, 'strike': true},
      },
      {'insert': ' plain\n'},
    ]);
    final span = notesSpan('biu plain', format, _style);

    expect(span.toPlainText(), 'biu plain');
    expect(styleOf(span, 'b').fontWeight, FontWeight.w700);
    expect(styleOf(span, 'i').fontStyle, FontStyle.italic);
    expect(
      styleOf(span, 'u').decoration,
      TextDecoration.combine([TextDecoration.underline, TextDecoration.lineThrough]),
    );
    expect(styleOf(span, ' plain').fontWeight, isNull);
  });

  test('lists get markers, numbering restarts after another line', () {
    Map<String, Object?> end(String? list) {
      return {
        'insert': '\n',
        if (list != null) 'attributes': {'list': list},
      };
    }

    final format = jsonEncode([
      {'insert': 'a'},
      end('ordered'),
      {'insert': 'b'},
      end('ordered'),
      {'insert': 'c'},
      end('bullet'),
      {'insert': 'd'},
      end('ordered'),
      {'insert': 'e'},
      end('checked'),
      {'insert': 'f'},
      end('unchecked'),
      {'insert': 'g'},
      end(null),
    ]);

    expect(
      notesSpan('a\nb\nc\nd\ne\nf\ng', format, _style).toPlainText(),
      '1.  a\n2.  b\n•  c\n1.  d\n${glyph(Icons.check_box_outlined)}  e\n'
      '${glyph(Icons.check_box_outline_blank_rounded)}  f\ng',
    );
  });

  test('headings are larger', () {
    final format = jsonEncode([
      {'insert': 'Title'},
      {
        'insert': '\n',
        'attributes': {'header': 1},
      },
      {'insert': 'text\n'},
    ]);
    final span = notesSpan('Title\ntext', format, _style);

    expect(styleOf(span, 'Title').fontSize, greaterThan(_style.fontSize!));
    expect(styleOf(span, 'text').fontSize, _style.fontSize);
  });
}
