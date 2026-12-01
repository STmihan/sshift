import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/features/calendar/widgets/day_popover/popover_entry_row.dart';

void main() {
  const leadingKey = Key('leading');

  Future<double> heightWithNotes(WidgetTester tester, int lines) async {
    final notes = [for (var i = 0; i < lines; i++) 'note $i'].join('\n');

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Material(
          child: Align(
            alignment: Alignment.topLeft,
            child: PopoverEntryRow(
              leading: const SizedBox(key: leadingKey, width: 10, height: 10),
              title: 'Title',
              subtitle: 'Subtitle',
              location: '',
              notes: notes,
              trailing: '11h',
              earned: '',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    return tester.getSize(find.textContaining('note 0')).height;
  }

  testWidgets('notes render up to four lines and show that more is hidden', (tester) async {
    final two = await heightWithNotes(tester, 2);
    final four = await heightWithNotes(tester, 4);

    expect(four, greaterThan(two));
    expect(find.text('note 0\nnote 1\nnote 2\nnote 3'), findsOneWidget);

    final ten = await heightWithNotes(tester, 10);

    expect(ten, four);
    expect(find.text('note 0\nnote 1\nnote 2\nnote 3…'), findsOneWidget);
  });

  testWidgets('leading and trailing stay next to the title of a tall row', (tester) async {
    await heightWithNotes(tester, 4);

    final title = tester.getCenter(find.text('Title')).dy;

    expect(tester.getCenter(find.byKey(leadingKey)).dy, closeTo(title, 6));
    expect(tester.getCenter(find.text('11h')).dy, closeTo(title, 6));
  });
}
