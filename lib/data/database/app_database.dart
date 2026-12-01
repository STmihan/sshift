import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/logger.dart';
import 'app_database.steps.dart';
import 'tables/attachments_table.dart';
import 'tables/events_table.dart';
import 'tables/settings_table.dart';
import 'tables/shift_templates_table.dart';
import 'tables/shifts_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ShiftTemplates, Shifts, Events, Attachments, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'sshift'));

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from > to) {
        talker.warning('Database schema $from is newer than $to, opening it as is');

        return;
      }

      await _upgrade(m, from, to);
    },
  );

  OnUpgrade get _upgrade => stepByStep(
    from1To2: (m, schema) async {
      await m.createTable(schema.attachments);
      await m.createIndex(schema.attachmentsShift);
    },
    from2To3: (m, schema) async {
      await customStatement('DROP INDEX IF EXISTS attachments_shift');
      await m.alterTable(
        TableMigration(
          schema.attachments,
          columnTransformer: {
            schema.attachments.ownerType: const Constant('shift'),
            schema.attachments.ownerId: const CustomExpression<String>('shift_id'),
          },
          newColumns: [schema.attachments.ownerType, schema.attachments.ownerId],
        ),
      );
      await m.createIndex(schema.attachmentsOwner);
    },
    from3To4: (m, schema) async {
      await transaction(() async {
        await _addColumnIfMissing(m, schema.shiftTemplates, schema.shiftTemplates.reminderOffset);
        await _addColumnIfMissing(m, schema.shifts, schema.shifts.reminderOffset);
        await _addColumnIfMissing(m, schema.events, schema.events.reminderOffset);
      });
    },
    from4To5: (m, schema) async {
      await m.createTable(schema.settings);
    },
    from5To6: (m, schema) async {
      await transaction(() async {
        await _addColumnIfMissing(m, schema.shifts, schema.shifts.title);
        await _addColumnIfMissing(m, schema.shifts, schema.shifts.color);
      });
    },
    from6To7: (m, schema) async {
      await _addColumnIfMissing(m, schema.shifts, schema.shifts.icon);
    },
    from7To8: (m, schema) async {
      await transaction(() async {
        await _addColumnIfMissing(m, schema.shifts, schema.shifts.notesFormat);
        await _addColumnIfMissing(m, schema.events, schema.events.notesFormat);
      });
    },
  );

  Future<void> _addColumnIfMissing(Migrator m, TableInfo<Table, Object?> table, GeneratedColumn<Object> column) async {
    final existing = await customSelect('PRAGMA table_info(${table.actualTableName})').get();
    final alreadyAdded = existing.any((row) => row.read<String>('name') == column.name);

    if (alreadyAdded) {
      return;
    }

    await m.addColumn(table, column);
  }
}
