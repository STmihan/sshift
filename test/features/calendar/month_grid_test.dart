import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sshift/features/calendar/layout/month_layout.dart';
import 'package:sshift/features/calendar/widgets/day_cell.dart';

import 'month_grid_harness.dart';

void main() {
  final day = DateTime(2026, 11, 10);

  setUpAll(initializeDateFormatting);

  Finder timeText() => find.text('10:00');

  void expectInsideContainer(WidgetTester tester, Finder text) {
    final container = find.ancestor(of: text, matching: find.byType(Container)).first;
    final outer = tester.getRect(container).inflate(0.01);
    final inner = tester.getRect(text);

    expect(outer.contains(inner.topLeft), isTrue, reason: '$inner is outside of $outer');
    expect(outer.contains(inner.bottomRight), isTrue, reason: '$inner is outside of $outer');
  }

  group('ShiftChip', () {
    testWidgets('shows the full title when there is room', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day)]);

      await harness.pump(tester, width: 700);
      await tester.pumpAndSettle();

      expect(find.text(MonthGridHarness.templateTitle), findsOneWidget);
      expect(find.text(MonthGridHarness.templateIcon), findsNothing);
    });

    testWidgets('shows the icon in compact mode', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day)], compact: true);

      await harness.pump(tester, width: 700);
      await tester.pumpAndSettle();

      expect(find.text(MonthGridHarness.templateIcon), findsOneWidget);
      expect(find.text(MonthGridHarness.templateTitle), findsNothing);
    });

    testWidgets('shows the time of a timed shift', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day)]);

      await harness.pump(tester);
      await tester.pumpAndSettle();

      expect(timeText(), findsOneWidget);
    });

    testWidgets('shows no time for an all-day shift', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day, allDay: true)]);

      await harness.pump(tester);
      await tester.pumpAndSettle();

      expect(timeText(), findsNothing);
      expect(find.text(MonthGridHarness.templateTitle), findsOneWidget);
    });
  });

  group('EventLine', () {
    const title = 'Team lunch with everyone today';

    testWidgets('long title spans several lines', (tester) async {
      final harness = MonthGridHarness(events: [testEvent(day, title)]);

      await harness.pump(tester, width: 700);
      await tester.pumpAndSettle();

      final text = tester.widget<Text>(find.text(title));

      expect(text.maxLines, greaterThan(1));
      expect(tester.getSize(find.text(title)).height, greaterThan(text.style!.fontSize! * 2));
    });

    testWidgets('long title takes one line in compact mode', (tester) async {
      final harness = MonthGridHarness(events: [testEvent(day, title)], compact: true);

      await harness.pump(tester, width: 700);
      await tester.pumpAndSettle();

      final text = tester.widget<Text>(find.text(title));

      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.getSize(find.text(title)).height, lessThan(text.style!.fontSize! * 2));
    });
  });

  group('MonthGrid', () {
    testWidgets('changing items while the weeks animate does not overflow', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day)]);

      await harness.pump(tester, height: 500);
      await tester.pumpAndSettle();

      harness.emitEvents([for (var i = 0; i < 4; i++) testEvent(day, 'Event $i', id: 'e$i')]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 60));

      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Event 0'), findsOneWidget);
    });

    testWidgets('day taps report the cell rect', (tester) async {
      final harness = MonthGridHarness();
      DateTime? tapped;
      Rect? rect;

      await harness.pump(
        tester,
        onDayTap: (d, r) {
          tapped = d;
          rect = r;
        },
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byWidgetPredicate((w) => w is DayCell && w.day == day));

      expect(tapped, day);
      expect(rect!.width, greaterThan(0));
      expect(rect!.height, greaterThanOrEqualTo(minWeekHeight - 2 * cellMargin - 1));
    });

    testWidgets('title falls back to the icon after the font scale grows', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day)]);

      await harness.pump(tester, width: 700);
      await tester.pumpAndSettle();

      expect(find.text(MonthGridHarness.templateTitle), findsOneWidget);

      await harness.pump(tester, width: 700, textScale: 4);
      await tester.pumpAndSettle();

      expect(find.text(MonthGridHarness.templateTitle), findsNothing);
      expect(find.text(MonthGridHarness.templateIcon), findsOneWidget);
    });

    testWidgets('title falls back to the icon after the width shrinks', (tester) async {
      final harness = MonthGridHarness(shifts: [testShift(day)]);

      await harness.pump(tester, width: 700);
      await tester.pumpAndSettle();

      expect(find.text(MonthGridHarness.templateTitle), findsOneWidget);

      await harness.pump(tester, width: 140);
      await tester.pumpAndSettle();

      expect(find.text(MonthGridHarness.templateTitle), findsNothing);
      expect(find.text(MonthGridHarness.templateIcon), findsOneWidget);
    });

    testWidgets('large font scale on a narrow screen crops nothing', (tester) async {
      final harness = MonthGridHarness(
        shifts: [
          testShift(day),
          testShift(DateTime(2026, 11, 11), id: 's2'),
        ],
        events: [
          for (var i = 0; i < 6; i++) testEvent(DateTime(2026, 11, 12), 'Long event title $i', id: 'e$i'),
          testEvent(day, 'Long event title'),
        ],
      );

      await harness.pump(tester, textScale: 2);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(timeText(), findsNWidgets(2));

      for (var i = 0; i < 2; i++) {
        expectInsideContainer(tester, timeText().at(i));
      }
    });
  });
}
