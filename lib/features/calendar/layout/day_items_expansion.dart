import '../../../domain/models/shift.dart';
import 'cell_text_metrics.dart';
import 'day_item.dart';
import 'day_item_kind.dart';
import 'month_layout.dart';

List<DayItem> expandDayItems(
  List<DayItem> items, {
  required double weekHeight,
  required bool compact,
  required CellTextMetrics metrics,
  required String? Function(Shift shift) titleOf,
}) {
  final result = [...items];
  var free = weekHeight - dayHeightFor(items);

  void replace(int index, DayItem item) {
    free -= item.height - result[index].height;
    result[index] = item;
  }

  List<int> indexesOf(DayItemKind kind) {
    return [
      for (final (index, item) in items.indexed)
        if (item.kind == kind) index,
    ];
  }

  final shifts = indexesOf(DayItemKind.shift);

  for (final index in shifts) {
    final shift = items[index].shift!;

    if (!shift.allDay && free >= lineHeight) {
      replace(index, DayItem.shift(shift, showTime: true));
    }
  }

  for (final index in compact ? const <int>[] : shifts) {
    final item = result[index];
    final shift = item.shift!;
    final fit = metrics.fitShiftTitle(titleOf(shift) ?? '', maxHeight: item.titleHeight + free);

    if (fit != null) {
      replace(index, DayItem.shift(shift, titleFit: fit, showTime: item.showTime));
    }
  }

  var growing = compact ? const <int>[] : indexesOf(DayItemKind.event);

  for (var lines = 1; growing.isNotEmpty; lines++) {
    final grown = <int>[];

    for (final index in growing) {
      final item = result[index];
      final event = item.event!;
      final fit = metrics.fitEventTitle(event.title, maxHeight: item.titleHeight + free, maxLines: lines);

      if (fit != null && fit.lines == lines) {
        replace(index, DayItem.event(event, titleFit: fit));
        grown.add(index);
      }
    }

    growing = grown;
  }

  return result;
}
