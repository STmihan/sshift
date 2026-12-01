import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/core/theme/shift_colors.dart';
import 'package:sshift/core/widgets/color_picker.dart';
import 'package:sshift/data/data_providers.dart';
import 'package:sshift/data/database/app_database.dart';
import 'package:sshift/data/settings/settings_store.dart';
import 'package:sshift/domain/models/shift.dart';
import 'package:sshift/domain/models/shift_template.dart';
import 'package:sshift/features/entries/notes/notes_toolbar.dart';
import 'package:sshift/features/entries/shift_sheet.dart';
import 'package:sshift/features/entries/widgets/notes_card.dart';
import 'package:sshift/features/templates/templates_providers.dart';
import 'package:sshift/l10n/app_localizations.dart';

import '../../helpers/fixtures.dart';

void main() {
  final day = DateTime(2026, 11, 9);
  final template = ShiftTemplate(id: 't1', title: 'Day', icon: 'D', color: shiftColors.first, updatedAt: day);
  late AppDatabase db;

  Future<void> openSheet(WidgetTester tester, Shift shift, {ShiftTemplate? type}) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await initializeDateFormatting();
    db = AppDatabase(NativeDatabase.memory());
    final settings = await SettingsStore.open(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          settingsStoreProvider.overrideWithValue(settings),
          templatesByIdProvider.overrideWithValue({'t1': type ?? template}),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            FlutterQuillLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ShiftSheet(shift: shift)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<ShiftRow> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final row = (await db.select(db.shifts).get()).single;

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();

    return row;
  }

  testWidgets('saves an own title and color', (tester) async {
    await openSheet(tester, shiftOn(day));
    await tester.enterText(find.byType(TextField).first, ' Extra ');
    final swatches = find.descendant(of: find.byType(ColorPicker), matching: find.byType(GestureDetector));

    await tester.tap(swatches.at(2));
    final row = await save(tester);

    expect((row.title, row.color), ('Extra', shiftColors[2]));
  });

  testWidgets('empty title and the color of the type make the shift follow its type', (tester) async {
    await openSheet(tester, shiftOn(day).copyWith(title: () => 'Extra', color: () => shiftColors[2]));
    await tester.enterText(find.byType(TextField).first, '');
    final swatches = find.descendant(of: find.byType(ColorPicker), matching: find.byType(GestureDetector));

    await tester.tap(swatches.first);
    final row = await save(tester);

    expect((row.title, row.color), (null, null));
  });

  Finder iconField() {
    return find.byType(TextField).at(1);
  }

  String iconText(WidgetTester tester) {
    return tester.widget<TextField>(iconField()).controller!.text;
  }

  testWidgets('icon follows the title until it is edited', (tester) async {
    await openSheet(tester, shiftOn(day));

    expect(iconText(tester), 'D');

    await tester.enterText(find.byType(TextField).first, 'Extra work');
    expect(iconText(tester), 'EW');

    await tester.enterText(iconField(), 'x1');
    await tester.enterText(find.byType(TextField).first, 'Other work');
    expect(iconText(tester), 'x1');

    final row = await save(tester);

    expect((row.title, row.icon), ('Other work', 'X1'));
  });

  testWidgets('automatic icon is not stored', (tester) async {
    await openSheet(tester, shiftOn(day));
    await tester.enterText(find.byType(TextField).first, 'Extra work');
    await tester.enterText(iconField(), 'ew');
    final row = await save(tester);

    expect((row.title, row.icon), ('Extra work', null));
  });

  testWidgets('own icon is kept on a plain save and removed when cleared', (tester) async {
    final shift = shiftOn(day).copyWith(icon: () => 'X1');

    await openSheet(tester, shift);
    expect(iconText(tester), 'X1');
    expect((await save(tester)).icon, 'X1');

    await openSheet(tester, shift);
    await tester.enterText(iconField(), '');
    expect((await save(tester)).icon, isNull);
  });

  testWidgets('saves notes, their format and the location', (tester) async {
    await openSheet(tester, shiftOn(day));
    await tester.enterText(find.byType(TextField).at(2), ' Mall ');
    await tester.tap(find.byType(NotesCard));
    await tester.pumpAndSettle();
    tester.widget<NotesToolbar>(find.byType(NotesToolbar)).controller
      ..replaceText(0, 0, 'Call', null)
      ..updateSelection(const TextSelection(baseOffset: 0, extentOffset: 4), ChangeSource.local)
      ..formatSelection(Attribute.bold);
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    final row = await save(tester);

    expect((row.notes, row.location), ('Call', 'Mall'));
    expect(row.notesFormat, contains('bold'));
  });

  testWidgets('saving without changes keeps following the type', (tester) async {
    await openSheet(tester, shiftOn(day));
    final row = await save(tester);

    expect((row.title, row.color), (null, null));
  });

  testWidgets('a type title with surrounding spaces still makes a plain save follow the type', (tester) async {
    await openSheet(tester, shiftOn(day), type: template.copyWith(title: ' Day '));
    final row = await save(tester);

    expect((row.title, row.color), (null, null));
  });
}
