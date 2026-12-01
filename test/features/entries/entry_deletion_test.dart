import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/data/data_providers.dart';
import 'package:sshift/data/database/app_database.dart';
import 'package:sshift/data/settings/settings_store.dart';
import 'package:sshift/domain/models/calendar_event.dart';
import 'package:sshift/features/entries/event_sheet.dart';
import 'package:sshift/features/entries/shift_sheet.dart';
import 'package:sshift/features/templates/templates_providers.dart';
import 'package:sshift/l10n/app_localizations.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/recording_schedule_repository.dart';

void main() {
  final day = DateTime(2026, 11, 9);
  final shift = shiftOn(day);
  final event = CalendarEvent(id: 'e1', day: day, title: 'Doctor', startMinute: 0, endMinute: 60, updatedAt: day);
  final sheets = <String, (Widget, String)>{
    'shift': (ShiftSheet(shift: shift), shift.id),
    'event': (EventSheet(event: event), event.id),
  };

  for (final MapEntry(key: name, value: (sheet, id)) in sheets.entries) {
    testWidgets('$name is deleted only after confirmation', (tester) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await initializeDateFormatting();
      final db = AppDatabase(NativeDatabase.memory());
      final settings = await SettingsStore.open(db);
      final schedule = RecordingScheduleRepository(db);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            settingsStoreProvider.overrideWithValue(settings),
            scheduleRepositoryProvider.overrideWithValue(schedule),
            templatesByIdProvider.overrideWithValue(const {}),
          ],
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: sheet),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> answer(String label) async {
        await tester.tap(find.byIcon(Icons.delete_outline_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await answer('Cancel');
      expect(schedule.deleted, isEmpty);

      await answer('Delete');
      expect(schedule.deleted, [id]);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await db.close();
    });
  }
}
