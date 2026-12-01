import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/utils/notes_format.dart';

void main() {
  final format = jsonEncode([
    {'insert': 'Call '},
    {
      'insert': 'Masha',
      'attributes': {'bold': true},
    },
    {'insert': '\n'},
  ]);

  test('format of the same text is valid, outer whitespace does not matter', () {
    expect(validNotesFormat(format, notes: 'Call Masha'), format);
    expect(validNotesFormat(format, notes: ' Call Masha\n'), format);
  });

  test('format is dropped when the notes were edited without it', () {
    expect(validNotesFormat(format, notes: 'Call Masha today'), isNull);
    expect(validNotesFormat(format, notes: ''), isNull);
  });

  test('format without any formatting is dropped', () {
    expect(
      validNotesFormat(
        jsonEncode([
          {'insert': 'Call\n'},
        ]),
        notes: 'Call',
      ),
      isNull,
    );
  });

  test('malformed format is dropped', () {
    const broken = [
      'not json',
      '{}',
      '[1]',
      '[{"insert": 1}]',
      '[{"insert": {"image": "x"}}]',
      '[{"insert": "a", "attributes": 1}]',
      '[{"delete": 3}]',
      '',
    ];

    for (final value in broken) {
      expect(validNotesFormat(value, notes: 'a'), isNull, reason: value);
    }

    expect(validNotesFormat(null, notes: 'a'), isNull);
  });
}
