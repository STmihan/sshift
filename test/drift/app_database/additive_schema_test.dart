import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

const _firstSupportedVersion = 5;

typedef _Json = Map<String, dynamic>;

Map<String, Map<String, _Json>> _columnsByTable(int version) {
  final file = File('drift_schemas/app_database/drift_schema_v$version.json');
  final schema = jsonDecode(file.readAsStringSync()) as _Json;
  final entities = (schema['entities'] as List<dynamic>).cast<_Json>().where((e) => e['type'] == 'table');

  return {
    for (final table in entities.map((e) => e['data'] as _Json))
      table['name'] as String: {
        for (final column in (table['columns'] as List<dynamic>).cast<_Json>()) column['name'] as String: column,
      },
  };
}

void main() {
  final versions = GeneratedHelper.versions.where((v) => v >= _firstSupportedVersion).toList();

  for (final (index, version) in versions.skip(1).indexed) {
    test('schema v$version only adds to v${versions[index]}', () {
      final before = _columnsByTable(versions[index]);
      final after = _columnsByTable(version);

      for (final MapEntry(key: table, value: columns) in before.entries) {
        expect(after.keys, contains(table));

        for (final MapEntry(key: name, value: column) in columns.entries) {
          final kept = after[table]![name];

          expect(kept, isNotNull, reason: '$table.$name was removed or renamed');
          expect(
            (kept!['moor_type'], kept['nullable'], kept['customConstraints'], kept['default_dart']),
            (column['moor_type'], column['nullable'], column['customConstraints'], column['default_dart']),
            reason: '$table.$name was changed',
          );
        }

        for (final MapEntry(key: name, value: column) in after[table]!.entries) {
          if (!columns.containsKey(name)) {
            expect(
              column['nullable'] == true || column['default_dart'] != null,
              isTrue,
              reason: '$table.$name is new and must be nullable or have an SQL default',
            );
          }
        }
      }
    });
  }
}
