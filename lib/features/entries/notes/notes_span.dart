import 'package:flutter/material.dart';

import '../../../core/utils/notes_format.dart';

const _headingScales = {1: 1.35, 2: 1.2};

TextSpan notesSpan(String notes, String? format, TextStyle style) {
  final operations = parseNotesFormat(validNotesFormat(format, notes: notes));

  if (operations == null) {
    return TextSpan(text: notes.trim(), style: style);
  }

  final spans = <InlineSpan>[];
  final lines = _linesOf(operations);
  var number = 0;

  for (final (index, line) in lines.indexed) {
    final list = line.attributes['list'];
    final scale = _headingScales[line.attributes['header']];
    final lineStyle = scale == null
        ? style
        : style.copyWith(fontSize: style.fontSize! * scale, fontWeight: FontWeight.w700);

    number = list == 'ordered' ? number + 1 : 0;
    spans
      ..addAll(_listPrefix(list, number, lineStyle))
      ..addAll([
        for (final part in line.parts) TextSpan(text: part.text, style: _inlineStyle(lineStyle, part.attributes)),
      ]);

    if (index < lines.length - 1) {
      spans.add(const TextSpan(text: '\n'));
    }
  }

  return TextSpan(style: style, children: spans);
}

List<({List<NotesOperation> parts, Map<String, Object?> attributes})> _linesOf(List<NotesOperation> operations) {
  final lines = <({List<NotesOperation> parts, Map<String, Object?> attributes})>[];
  var parts = <NotesOperation>[];

  for (final operation in operations) {
    final pieces = operation.text.split('\n');

    for (final (index, piece) in pieces.indexed) {
      if (piece.isNotEmpty) {
        parts.add((text: piece, attributes: operation.attributes));
      }

      if (index < pieces.length - 1) {
        lines.add((parts: parts, attributes: operation.attributes));
        parts = [];
      }
    }
  }

  if (parts.isNotEmpty) {
    lines.add((parts: parts, attributes: const {}));
  }

  final first = lines.indexWhere((line) => line.parts.isNotEmpty);
  final last = lines.lastIndexWhere((line) => line.parts.isNotEmpty);

  return first < 0 ? const [] : lines.sublist(first, last + 1);
}

List<TextSpan> _listPrefix(Object? list, int number, TextStyle style) {
  return switch (list) {
    'bullet' => [TextSpan(text: '•  ', style: style)],
    'ordered' => [TextSpan(text: '$number.  ', style: style)],
    'checked' => _iconPrefix(Icons.check_box_outlined, style),
    'unchecked' => _iconPrefix(Icons.check_box_outline_blank_rounded, style),
    _ => const [],
  };
}

List<TextSpan> _iconPrefix(IconData icon, TextStyle style) {
  return [
    TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: style.copyWith(fontFamily: icon.fontFamily),
    ),
    TextSpan(text: '  ', style: style),
  ];
}

TextStyle _inlineStyle(TextStyle style, Map<String, Object?> attributes) {
  final decorations = [
    if (attributes['underline'] == true) TextDecoration.underline,
    if (attributes['strike'] == true) TextDecoration.lineThrough,
  ];

  return style.copyWith(
    fontWeight: attributes['bold'] == true ? FontWeight.w700 : null,
    fontStyle: attributes['italic'] == true ? FontStyle.italic : null,
    decoration: decorations.isEmpty ? null : TextDecoration.combine(decorations),
  );
}
