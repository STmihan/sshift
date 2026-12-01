import 'dart:convert';

const _allowedAttributes = <String, Set<Object>>{
  'bold': {true},
  'italic': {true},
  'underline': {true},
  'strike': {true},
  'header': {1, 2},
  'list': {'bullet', 'ordered', 'checked', 'unchecked'},
};

typedef NotesOperation = ({String text, Map<String, Object?> attributes});

List<NotesOperation>? parseNotesFormat(String? format) {
  if (format == null) {
    return null;
  }

  final Object? json;

  try {
    json = jsonDecode(format);
  } on FormatException {
    return null;
  }

  if (json is! List<Object?>) {
    return null;
  }

  final operations = <NotesOperation>[];

  for (final item in json) {
    if (item is! Map<String, Object?>) {
      return null;
    }

    final text = item['insert'];
    final attributes = item['attributes'] ?? const <String, Object?>{};

    if (text is! String || attributes is! Map<String, Object?>) {
      return null;
    }

    operations.add((
      text: text,
      attributes: {
        for (final MapEntry(:key, :value) in attributes.entries)
          if (_allowedAttributes[key]?.contains(value) ?? false) key: value,
      },
    ));
  }

  return operations;
}

String? validNotesFormat(String? format, {required String notes}) {
  final operations = parseNotesFormat(format);

  if (operations == null || operations.every((operation) => operation.attributes.isEmpty)) {
    return null;
  }

  return operations.map((operation) => operation.text).join().trim() == notes.trim() ? format : null;
}
