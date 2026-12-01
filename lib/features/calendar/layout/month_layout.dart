import 'dart:math' as math;

import '../../../domain/models/calendar_event.dart';
import '../../../domain/models/shift.dart';
import 'day_item.dart';

const weekdayHeaderHeight = 26.0;
const dayNumberHeight = 24.0;
const fullChipHeight = 30.0;
const lineHeight = 15.0;
const itemGap = 2.0;
const cellPadding = 5.0;
const maxDayLines = 4;
const gridMargin = 6.0;
const cellMargin = 1.5;
const cellInset = 1.5;
const cellTextLineFactor = 1.25;
const cellTextVerticalInset = 1.5;
const shiftTitleFontSizes = [9.5, 8.5];
const shiftTitleInset = 1.0;
const maxShiftTitleLines = 3;
const eventFontSizes = [10.0, 9.0, 8.5];
const eventInset = 1.0;
const eventDotSize = 5.0;
const eventDotGap = 2.5;
const eventTextInset = eventInset + eventDotSize + eventDotGap;
const maxFillWeekHeight = 120.0;
const minWeekHeight = dayNumberHeight + fullChipHeight + itemGap + cellPadding;

List<DayItem> dayItemsFor(List<Shift> shifts, List<CalendarEvent> events, {required bool painting}) {
  final items = <DayItem>[if (painting && shifts.isEmpty) const DayItem.slot()];

  final lines = [for (final s in shifts) DayItem.shift(s), for (final e in events) DayItem.event(e)];

  if (lines.length <= maxDayLines) {
    return [...items, ...lines];
  }

  return [...items, ...lines.take(maxDayLines - 1), DayItem.more(lines.length - (maxDayLines - 1))];
}

double dayHeightFor(List<DayItem> items) {
  return items.fold(dayNumberHeight + cellPadding, (height, item) => height + item.height + itemGap);
}

double weekHeightFor(Iterable<List<DayItem>> days) {
  return days.map(dayHeightFor).fold(minWeekHeight, math.max);
}

double cellContentWidth(double gridWidth) {
  return gridWidth / DateTime.daysPerWeek - 2 * (cellMargin + cellInset);
}

List<double> fillWeekHeights(List<double> needed, double available) {
  var fill = (available / needed.length).clamp(minWeekHeight, maxFillWeekHeight);
  final tall = needed.where((h) => h > fill).toList();

  if (tall.isNotEmpty && tall.length < needed.length) {
    final rest = (available - tall.fold(0.0, (a, b) => a + b)) / (needed.length - tall.length);

    fill = rest.clamp(minWeekHeight, maxFillWeekHeight);
  }

  return [for (final h in needed) math.max(h, fill)];
}
