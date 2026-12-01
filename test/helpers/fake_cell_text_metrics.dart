import 'dart:math' as math;

import 'package:sshift/features/calendar/layout/cell_text_metrics.dart';
import 'package:sshift/features/calendar/layout/month_layout.dart';
import 'package:sshift/features/calendar/layout/title_fit.dart';

class FakeCellTextMetrics implements CellTextMetrics {
  const FakeCellTextMetrics(this.linesByTitle);

  static const extraLine = 12.0;

  final Map<String, int> linesByTitle;

  @override
  TitleFit? fitShiftTitle(String title, {required double maxHeight}) {
    return _fit(linesByTitle[title], maxHeight);
  }

  @override
  TitleFit? fitEventTitle(String title, {required double maxHeight, required int maxLines}) {
    return _fit(math.min(linesByTitle[title]!, maxLines), maxHeight);
  }

  TitleFit? _fit(int? lines, double maxHeight) {
    if (lines == null) {
      return null;
    }

    final height = lineHeight + (lines - 1) * extraLine;

    return height > maxHeight ? null : TitleFit(lines: lines, fontSize: 10, height: height);
  }
}
