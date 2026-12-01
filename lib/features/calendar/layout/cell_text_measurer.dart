import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'cell_text_metrics.dart';
import 'cell_text_styles.dart';
import 'month_layout.dart';
import 'title_fit.dart';

class CellTextMeasurer implements CellTextMetrics {
  CellTextMeasurer({
    required this._baseStyle,
    required this._textScaler,
    required this._textDirection,
    required this._boldText,
    required this._cellWidth,
  });

  factory CellTextMeasurer.of(BuildContext context, {required double cellWidth}) {
    return CellTextMeasurer(
      baseStyle: DefaultTextStyle.of(context).style,
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      boldText: MediaQuery.boldTextOf(context),
      cellWidth: cellWidth,
    );
  }

  final TextStyle _baseStyle;
  final TextScaler _textScaler;
  final TextDirection _textDirection;
  final bool _boldText;
  final double _cellWidth;
  final _measured = <(String, double, double), ({int lines, double lineHeight, bool breaksWords})>{};

  @override
  TitleFit? fitShiftTitle(String title, {required double maxHeight}) {
    if (title.isEmpty) {
      return null;
    }

    for (final fontSize in shiftTitleFontSizes) {
      final size = _measure(title, fontSize, _cellWidth - 2 * shiftTitleInset);
      final height = _blockHeight(size.lines, size.lineHeight);

      if (!size.breaksWords && size.lines <= maxShiftTitleLines && height <= maxHeight) {
        return TitleFit(lines: size.lines, fontSize: fontSize, height: height);
      }
    }

    return null;
  }

  @override
  TitleFit? fitEventTitle(String title, {required double maxHeight, required int maxLines}) {
    if (title.isEmpty) {
      return null;
    }

    final width = _cellWidth - eventTextInset;
    var fontSize = eventFontSizes.first;
    var size = _measure(title, fontSize, width);

    for (final candidate in eventFontSizes.skip(1)) {
      if (!size.breaksWords) {
        break;
      }

      fontSize = candidate;
      size = _measure(title, fontSize, width);
    }

    final lines = math.min(size.lines, maxLines);
    final height = _blockHeight(lines, size.lineHeight);

    return height > maxHeight ? null : TitleFit(lines: lines, fontSize: fontSize, height: height);
  }

  @override
  bool operator ==(Object other) {
    return other is CellTextMeasurer &&
        other._baseStyle == _baseStyle &&
        other._textScaler == _textScaler &&
        other._textDirection == _textDirection &&
        other._boldText == _boldText &&
        other._cellWidth == _cellWidth;
  }

  @override
  int get hashCode => Object.hash(_baseStyle, _textScaler, _textDirection, _boldText, _cellWidth);

  double _blockHeight(int lines, double textLineHeight) {
    return math.max(lineHeight, lines * textLineHeight + 2 * cellTextVerticalInset);
  }

  ({int lines, double lineHeight, bool breaksWords}) _measure(String text, double fontSize, double width) {
    return _measured.putIfAbsent((text, fontSize, width), () {
      final style = _baseStyle.merge(cellTitleStyle(fontSize));
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: _boldText ? style.copyWith(fontWeight: FontWeight.bold) : style,
        ),
        textScaler: _textScaler,
        textDirection: _textDirection,
      )..layout();
      final breaksWords = painter.minIntrinsicWidth > width;

      painter.layout(maxWidth: math.max(0, width));
      final lines = math.max(1, painter.computeLineMetrics().length);
      final result = (lines: lines, lineHeight: painter.height / lines, breaksWords: breaksWords);

      painter.dispose();

      return result;
    });
  }
}
