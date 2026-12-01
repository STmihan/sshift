import 'package:flutter/foundation.dart';

import '../../../domain/models/calendar_event.dart';
import '../../../domain/models/shift.dart';
import 'day_item_kind.dart';
import 'month_layout.dart';
import 'title_fit.dart';

@immutable
class DayItem {
  const DayItem.shift(Shift this.shift, {this.titleFit, this.showTime = false})
    : kind = DayItemKind.shift,
      event = null,
      hiddenCount = 0;

  const DayItem.event(CalendarEvent this.event, {this.titleFit})
    : kind = DayItemKind.event,
      shift = null,
      showTime = false,
      hiddenCount = 0;

  const DayItem.slot()
    : kind = DayItemKind.slot,
      shift = null,
      event = null,
      titleFit = null,
      showTime = false,
      hiddenCount = 0;

  const DayItem.more(this.hiddenCount)
    : kind = DayItemKind.more,
      shift = null,
      event = null,
      titleFit = null,
      showTime = false;

  final DayItemKind kind;
  final Shift? shift;
  final CalendarEvent? event;
  final TitleFit? titleFit;
  final bool showTime;
  final int hiddenCount;

  double get titleHeight => titleFit?.height ?? lineHeight;

  double get height => switch (kind) {
    DayItemKind.slot => fullChipHeight,
    DayItemKind.shift => titleHeight + (showTime ? lineHeight : 0),
    DayItemKind.event => titleHeight,
    DayItemKind.more => lineHeight,
  };
}
