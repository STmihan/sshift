import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/data/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;

const _updatedAt = 1792000000;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('schema migrations', () {
    const versions = GeneratedHelper.versions;

    for (final (i, fromVersion) in versions.indexed) {
      for (final toVersion in versions.skip(i + 1)) {
        test('from $fromVersion to $toVersion', () async {
          final schema = await verifier.schemaAt(fromVersion);
          final db = AppDatabase(schema.newConnection());

          await verifier.migrateAndValidate(db, toVersion);
          await db.close();
        });
      }
    }
  });

  test('migration from v1 to v2 keeps existing data', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.shiftTemplates,
            const v1.ShiftTemplatesData(
              id: 't1',
              title: 'Day',
              icon: 'D',
              color: 0xFFB0416E,
              allDay: 0,
              startMinute: 600,
              endMinute: 1260,
              breakMinutes: 30,
              payType: 1,
              payAmount: 350000,
              location: 'Office',
              sortOrder: 0,
              updatedAt: _updatedAt,
            ),
          )
          ..insert(
            oldDb.shifts,
            const v1.ShiftsData(
              id: 's1',
              templateId: 't1',
              day: 20261022,
              allDay: 0,
              startMinute: 600,
              endMinute: 1260,
              breakMinutes: 30,
              notes: 'Notes',
              location: 'Office',
              payType: 1,
              payAmount: 350000,
              updatedAt: _updatedAt,
            ),
          )
          ..insert(
            oldDb.events,
            const v1.EventsData(
              id: 'e1',
              day: 20261022,
              title: 'Meeting',
              allDay: 0,
              startMinute: 900,
              endMinute: 960,
              notes: '',
              location: '',
              payType: 0,
              payAmount: 0,
              updatedAt: _updatedAt,
            ),
          );
      },
      validateItems: (newDb) async {
        final templates = await newDb.select(newDb.shiftTemplates).get();
        final shifts = await newDb.select(newDb.shifts).get();
        final events = await newDb.select(newDb.events).get();

        expect(templates.single, isA<v2.ShiftTemplatesData>().having((t) => t.payAmount, 'payAmount', 350000));
        expect(shifts.single, isA<v2.ShiftsData>().having((s) => s.notes, 'notes', 'Notes'));
        expect(events.single, isA<v2.EventsData>().having((e) => e.title, 'title', 'Meeting'));
        expect(await newDb.select(newDb.attachments).get(), isEmpty);
      },
    );
  });

  test('migration from v2 to v3 turns shift attachments into owned attachments', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.attachments,
          const v2.AttachmentsData(
            id: 'a1',
            shiftId: 's1',
            name: 'photo.jpg',
            path: 's1/a1_photo.jpg',
            size: 1024,
            createdAt: _updatedAt,
          ),
        );
      },
      validateItems: (newDb) async {
        final attachments = await newDb.select(newDb.attachments).get();

        expect(
          attachments,
          [
            const v3.AttachmentsData(
              id: 'a1',
              ownerType: 'shift',
              ownerId: 's1',
              name: 'photo.jpg',
              path: 's1/a1_photo.jpg',
              size: 1024,
              createdAt: _updatedAt,
            ),
          ],
        );
      },
    );
  });

  test('migration from v3 to v4 adds empty reminders', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.shifts,
          const v3.ShiftsData(
            id: 's1',
            templateId: 't1',
            day: 20261022,
            allDay: 0,
            startMinute: 600,
            endMinute: 1260,
            breakMinutes: 0,
            notes: '',
            location: '',
            payType: 0,
            payAmount: 0,
            updatedAt: _updatedAt,
          ),
        );
      },
      validateItems: (newDb) async {
        final shifts = await newDb.select(newDb.shifts).get();

        expect(shifts.single.id, 's1');
        expect(shifts.single.reminderOffset, isNull);
      },
    );
  });

  test('users on schema v2 keep shifts and attachments when updating to v4', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 4,
      createOld: v2.DatabaseAtV2.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.shifts,
            const v2.ShiftsData(
              id: 's1',
              templateId: 't1',
              day: 20261022,
              allDay: 0,
              startMinute: 600,
              endMinute: 1260,
              breakMinutes: 0,
              notes: 'Notes',
              location: '',
              payType: 1,
              payAmount: 350000,
              updatedAt: _updatedAt,
            ),
          )
          ..insert(
            oldDb.attachments,
            const v2.AttachmentsData(
              id: 'a1',
              shiftId: 's1',
              name: 'photo.jpg',
              path: 's1/a1_photo.jpg',
              size: 1024,
              createdAt: _updatedAt,
            ),
          );
      },
      validateItems: (newDb) async {
        final shift = (await newDb.select(newDb.shifts).get()).single;
        final attachment = (await newDb.select(newDb.attachments).get()).single;

        expect(shift.payAmount, 350000);
        expect(shift.notes, 'Notes');
        expect(shift.reminderOffset, isNull);
        expect(attachment.ownerType, 'shift');
        expect(attachment.ownerId, 's1');
        expect(attachment.path, 's1/a1_photo.jpg');
      },
    );
  });

  test('users on schema v4 keep their data and get an empty settings table', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.shiftTemplates,
          const v4.ShiftTemplatesData(
            id: 't1',
            title: 'Day',
            icon: 'D',
            color: 0xFFB0416E,
            allDay: 0,
            startMinute: 600,
            endMinute: 1260,
            breakMinutes: 30,
            payType: 1,
            payAmount: 350000,
            location: 'Office',
            sortOrder: 0,
            updatedAt: _updatedAt,
            reminderOffset: -60,
          ),
        );
      },
      validateItems: (newDb) async {
        final template = (await newDb.select(newDb.shiftTemplates).get()).single;

        expect(template.title, 'Day');
        expect(template.reminderOffset, -60);
        expect(await newDb.select(newDb.settings).get(), isEmpty);
      },
    );
  });

  test('users on schema v5 keep their shifts without own title and color', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.shifts,
          const v5.ShiftsData(
            id: 's1',
            templateId: 't1',
            day: 20261022,
            allDay: 0,
            startMinute: 600,
            endMinute: 1260,
            breakMinutes: 30,
            notes: 'Notes',
            location: 'Office',
            payType: 1,
            payAmount: 350000,
            updatedAt: _updatedAt,
            reminderOffset: -60,
          ),
        );
      },
      validateItems: (newDb) async {
        final shift = (await newDb.select(newDb.shifts).get()).single;

        expect(shift.notes, 'Notes');
        expect(shift.payAmount, 350000);
        expect(shift.reminderOffset, -60);
        expect(shift.title, isNull);
        expect(shift.color, isNull);
      },
    );
  });

  test('users on schema v6 keep own titles and colors and get no own icon', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 6,
      newVersion: 7,
      createOld: v6.DatabaseAtV6.new,
      createNew: v7.DatabaseAtV7.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.shifts,
          const v6.ShiftsData(
            id: 's1',
            templateId: 't1',
            day: 20261022,
            allDay: 0,
            startMinute: 600,
            endMinute: 1260,
            breakMinutes: 30,
            notes: 'Notes',
            location: 'Office',
            payType: 1,
            payAmount: 350000,
            updatedAt: _updatedAt,
            title: 'Extra',
            color: 1,
          ),
        );
      },
      validateItems: (newDb) async {
        final shift = (await newDb.select(newDb.shifts).get()).single;

        expect((shift.title, shift.color), ('Extra', 1));
        expect(shift.notes, 'Notes');
        expect(shift.icon, isNull);
      },
    );
  });

  test('users on schema v7 keep notes and get no notes format', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 8,
      createOld: v7.DatabaseAtV7.new,
      createNew: v8.DatabaseAtV8.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.shifts,
            const v7.ShiftsData(
              id: 's1',
              templateId: 't1',
              day: 20261022,
              allDay: 0,
              startMinute: 600,
              endMinute: 1260,
              breakMinutes: 30,
              notes: 'Notes',
              location: 'Office',
              payType: 1,
              payAmount: 350000,
              updatedAt: _updatedAt,
              title: 'Extra',
              color: 1,
              icon: 'EX',
            ),
          )
          ..insert(
            oldDb.events,
            const v7.EventsData(
              id: 'e1',
              day: 20261022,
              title: 'Meeting',
              allDay: 0,
              startMinute: 900,
              endMinute: 960,
              notes: 'Event notes',
              location: '',
              payType: 0,
              payAmount: 0,
              updatedAt: _updatedAt,
            ),
          );
      },
      validateItems: (newDb) async {
        final shift = (await newDb.select(newDb.shifts).get()).single;
        final event = (await newDb.select(newDb.events).get()).single;

        expect((shift.notes, shift.title, shift.color, shift.icon), ('Notes', 'Extra', 1, 'EX'));
        expect(event.notes, 'Event notes');
        expect((shift.notesFormat, event.notesFormat), (null, null));
      },
    );
  });

  group('interrupted v5 to v6 upgrade', () {
    const insertShift =
        "INSERT INTO shifts (id, template_id, day, all_day, start_minute, end_minute, break_minutes, notes, location, pay_type, pay_amount, updated_at, reminder_offset) VALUES ('s1', 't1', 20261022, 0, 600, 1260, 30, 'Notes', 'Office', 1, 350000, $_updatedAt, -60)";

    Future<void> expectOpensWithDataIntact(InitializedSchema schema) async {
      final db = AppDatabase(schema.newConnection());
      final shift = (await db.select(db.shifts).get()).single;

      expect(shift.notes, 'Notes');
      expect(shift.payAmount, 350000);
      expect(shift.reminderOffset, -60);
      expect(shift.title, isNull);
      expect(shift.color, isNull);
      await db.close();

      final version = schema.rawDatabase.select('PRAGMA user_version').single.values.single;
      expect(version, GeneratedHelper.versions.last);
    }

    test('title column already added', () async {
      final schema = await verifier.schemaAt(5);
      schema.rawDatabase
        ..execute(insertShift)
        ..execute('ALTER TABLE shifts ADD COLUMN title TEXT NULL');
      expect(schema.rawDatabase.select('PRAGMA user_version').single.values.single, 5);

      await expectOpensWithDataIntact(schema);
    });

    test('title and color columns already added', () async {
      final schema = await verifier.schemaAt(5);
      schema.rawDatabase
        ..execute(insertShift)
        ..execute('ALTER TABLE shifts ADD COLUMN title TEXT NULL')
        ..execute('ALTER TABLE shifts ADD COLUMN color INTEGER NULL');
      expect(schema.rawDatabase.select('PRAGMA user_version').single.values.single, 5);

      await expectOpensWithDataIntact(schema);
    });
  });
}
