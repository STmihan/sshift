import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/data/database/app_database.dart';
import 'package:sshift/data/repositories/drift_attachments_repository.dart';
import 'package:sshift/data/repositories/drift_schedule_repository.dart';

import 'generated/schema.dart';

const _firstSupportedVersion = 5;
const _insertShift =
    'INSERT INTO shifts (id, template_id, day, all_day, start_minute, end_minute, break_minutes, notes, location, '
    "pay_type, pay_amount, updated_at, reminder_offset) VALUES ('s1', 't1', 20261022, 0, 600, 1260, 30, 'Notes', "
    "'Office', 1, 350000, 1792000000, -60)";

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  final current = GeneratedHelper.versions.last;

  Object? userVersion(InitializedSchema schema) {
    return schema.rawDatabase.select('PRAGMA user_version').single.values.single;
  }

  test('database of a newer build opens, keeps unknown data on writes and can be upgraded again', () async {
    final schema = await verifier.schemaAt(current);

    schema.rawDatabase
      ..execute(_insertShift)
      ..execute('ALTER TABLE shifts ADD COLUMN future TEXT NULL')
      ..execute('CREATE TABLE future_table (id TEXT NOT NULL PRIMARY KEY)')
      ..execute("INSERT INTO future_table VALUES ('f1')")
      ..execute("UPDATE shifts SET future = 'kept'")
      ..execute('PRAGMA user_version = ${current + 1}');

    final db = AppDatabase(schema.newConnection());
    final schedule = DriftScheduleRepository(db, DriftAttachmentsRepository(db));
    final day = DateTime(2026, 10, 22);
    final shift = (await schedule.getShifts(day, DateTime(2026, 10, 23))).single;

    expect(shift.notes, 'Notes');

    await schedule.upsertShift(shift.copyWith(notes: 'Edited'));
    await schedule.upsertShift(shift.copyWith(title: () => 'Extra', color: () => 1, icon: () => 'EX'));
    await db.close();

    final row = schema.rawDatabase.select('SELECT title, icon, future FROM shifts').single;

    expect(row.values, ['Extra', 'EX', 'kept']);
    expect(schema.rawDatabase.select('SELECT id FROM future_table'), hasLength(1));
    expect(userVersion(schema), current);
  });

  for (final lowered in [for (var v = _firstSupportedVersion; v < current; v++) v]) {
    test('data survives a round trip through a build with schema v$lowered', () async {
      final schema = await verifier.schemaAt(current);

      schema.rawDatabase
        ..execute(_insertShift)
        ..execute("UPDATE shifts SET title = 'Extra', color = 1, icon = 'EX'")
        ..execute('PRAGMA user_version = $lowered');

      final db = AppDatabase(schema.newConnection());
      final shift = (await db.select(db.shifts).get()).single;

      expect((shift.notes, shift.payAmount), ('Notes', 350000));
      expect((shift.title, shift.color, shift.icon), ('Extra', 1, 'EX'));
      await db.close();
      expect(userVersion(schema), current);
    });
  }
}
