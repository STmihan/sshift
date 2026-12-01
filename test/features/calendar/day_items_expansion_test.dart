import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/domain/models/calendar_event.dart';
import 'package:sshift/domain/models/shift.dart';
import 'package:sshift/features/calendar/layout/day_item.dart';
import 'package:sshift/features/calendar/layout/day_item_kind.dart';
import 'package:sshift/features/calendar/layout/day_items_expansion.dart';
import 'package:sshift/features/calendar/layout/month_layout.dart';

import '../../helpers/fake_cell_text_metrics.dart';
import '../../helpers/fixtures.dart';

final _day = DateTime(2026, 11, 9);
final _shift = shiftOn(_day);

CalendarEvent _event(String title) {
  return CalendarEvent(id: title, day: _day, title: title, startMinute: 0, endMinute: 60, updatedAt: _day);
}

List<DayItem> _expand(
  List<Shift> shifts,
  List<CalendarEvent> events, {
  required double weekHeight,
  Map<String, int> lines = const {},
  bool painting = false,
  bool compactShifts = false,
}) {
  return expandDayItems(
    dayItemsFor(shifts, events, painting: painting),
    weekHeight: weekHeight,
    compactShifts: compactShifts,
    metrics: FakeCellTextMetrics(lines),
    titleOf: (_) => 'Shift',
  );
}

void main() {
  test('tight week keeps time and shows a one-line title', () {
    final item = _expand([_shift], [], weekHeight: minWeekHeight, lines: {'Shift': 1}).single;

    expect(item.showTime, isTrue);
    expect(item.titleFit!.lines, 1);
    expect(item.height, fullChipHeight);
  });

  test('title falls back to the icon when it does not fit completely', () {
    final tight = _expand([_shift], [], weekHeight: minWeekHeight, lines: {'Shift': 2}).single;
    final roomy = _expand([_shift], [], weekHeight: 90, lines: {'Shift': 2}).single;

    expect(tight.titleFit, isNull);
    expect(tight.showTime, isTrue);
    expect(roomy.titleFit!.lines, 2);
  });

  test('all-day shift has no time and gives its space to the title', () {
    final item = _expand([_shift.copyWith(allDay: true)], [], weekHeight: minWeekHeight, lines: {'Shift': 2}).single;

    expect(item.showTime, isFalse);
    expect(item.titleFit!.lines, 2);
  });

  test('compact mode keeps shift icons while events still grow', () {
    final items = _expand(
      [_shift],
      [_event('Long')],
      weekHeight: 120,
      lines: {'Shift': 1, 'Long': 3},
      compactShifts: true,
    );

    expect(items.first.titleFit, isNull);
    expect(items.first.showTime, isTrue);
    expect(items.last.titleFit!.lines, 3);
  });

  test('shift with an event shows its time when there is room', () {
    final items = _expand([_shift], [_event('Lessons')], weekHeight: 90, lines: {'Shift': 1, 'Lessons': 1});

    expect(items.first.showTime, isTrue);
    expect(items.last.titleFit!.lines, 1);
  });

  test('event grows line by line up to the free space', () {
    final items = _expand([], [_event('Long')], weekHeight: minWeekHeight + 12, lines: {'Long': 5});

    expect(items.single.titleFit!.lines, 3);
  });

  test('events share free space evenly', () {
    final items = _expand([], [_event('A'), _event('B')], weekHeight: 90, lines: {'A': 4, 'B': 4});

    expect(items.map((item) => item.titleFit!.lines), [2, 2]);
  });

  test('content never exceeds the week height and the week height never depends on titles', () {
    const lines = {'Shift': 3, 'A': 6, 'B': 2, 'C': 1, 'D': 4};
    final shifts = [_shift, shiftOn(_day, templateId: 't2')];
    final cases = [
      ([_shift], <CalendarEvent>[]),
      (shifts, [_event('A')]),
      (shifts, [_event('A'), _event('B'), _event('C')]),
      (<Shift>[], [_event('A'), _event('D')]),
      (<Shift>[], <CalendarEvent>[]),
    ];

    for (final (dayShifts, events) in cases) {
      for (final painting in [false, true]) {
        final minimal = dayItemsFor(dayShifts, events, painting: painting);
        final needed = weekHeightFor([minimal]);

        for (final extra in [0.0, 7.0, 20.0, 60.0]) {
          final items = _expand(dayShifts, events, weekHeight: needed + extra, lines: lines, painting: painting);

          expect(dayHeightFor(items), lessThanOrEqualTo(needed + extra));
          expect(items.length, minimal.length);
        }
      }
    }
  });

  test('crowded day keeps the hidden counter', () {
    final events = [for (final title in 'ABCDE'.split('')) _event(title)];
    final items = _expand([], events, weekHeight: 120, lines: {for (final e in events) e.title: 1});

    expect(items.last.kind, DayItemKind.more);
    expect(items.last.hiddenCount, 2);
  });
}
