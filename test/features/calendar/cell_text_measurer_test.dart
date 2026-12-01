import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/features/calendar/layout/cell_text_measurer.dart';
import 'package:sshift/features/calendar/layout/month_layout.dart';

CellTextMeasurer _measurer({double cellWidth = 50, double scale = 1}) {
  return CellTextMeasurer(
    baseStyle: const TextStyle(fontFamily: 'FlutterTest'),
    textScaler: TextScaler.linear(scale),
    textDirection: TextDirection.ltr,
    boldText: false,
    cellWidth: cellWidth,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('wraps a shift title between words', () {
    final fit = _measurer().fitShiftTitle('abcd efgh', maxHeight: 100)!;

    expect(fit.lines, 2);
    expect(fit.fontSize, shiftTitleFontSizes.first);
  });

  test('uses a smaller font before giving up on a long word', () {
    expect(_measurer().fitShiftTitle('abcde', maxHeight: 100)!.fontSize, 9.5);
    expect(_measurer(cellWidth: 45).fitShiftTitle('abcde', maxHeight: 100)!.fontSize, 8.5);
  });

  test('never splits a word of a shift title', () {
    expect(_measurer().fitShiftTitle('abcdefgh', maxHeight: 100), isNull);
  });

  test('rejects a shift title that is too tall or empty', () {
    expect(_measurer().fitShiftTitle('abcd efgh', maxHeight: lineHeight), isNull);
    expect(_measurer().fitShiftTitle('a b c d e f abcd abcd abcd', maxHeight: 100), isNull);
    expect(_measurer().fitShiftTitle('', maxHeight: 100), isNull);
  });

  test('event titles may split words and are limited by lines', () {
    final measurer = _measurer();

    expect(measurer.fitEventTitle('abcdefghi', maxHeight: 100, maxLines: 9)!.lines, 3);
    expect(measurer.fitEventTitle('abcdefghi', maxHeight: 100, maxLines: 2)!.lines, 2);
  });

  test('larger system font needs more space', () {
    final normal = _measurer().fitShiftTitle('ab cd', maxHeight: 100)!;
    final scaled = _measurer(scale: 2).fitShiftTitle('ab cd', maxHeight: 100)!;

    expect(scaled.height, greaterThan(normal.height));
  });

  test('measurers with equal inputs are equal and any changed input makes them differ', () {
    expect(_measurer(), _measurer());
    expect(_measurer().hashCode, _measurer().hashCode);
    expect(_measurer(), isNot(_measurer(cellWidth: 51)));
    expect(_measurer(), isNot(_measurer(scale: 2)));
  });

  test('a new width or scale gives fresh results instead of cached ones', () {
    final narrow = _measurer(cellWidth: 45).fitShiftTitle('abcde', maxHeight: 100)!;
    final wide = _measurer().fitShiftTitle('abcde', maxHeight: 100)!;
    final scaled = _measurer(scale: 3).fitShiftTitle('abcde', maxHeight: 100);

    expect(narrow.fontSize, 8.5);
    expect(wide.fontSize, 9.5);
    expect(scaled, isNull);
  });

  test('event title keeps the first font size when no word breaks', () {
    expect(_measurer(cellWidth: 100).fitEventTitle('ab cd', maxHeight: 100, maxLines: 3)!.fontSize, 10);
  });
}
