import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/widgets/capped_text.dart';

void main() {
  const fontSize = 10.0;

  Future<Text> pump(WidgetTester tester, String text, {double width = 200, int maxLines = 4}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: width,
            child: CappedText(
              text,
              maxLines: maxLines,
              style: const TextStyle(fontSize: fontSize, height: 1, letterSpacing: 0),
            ),
          ),
        ),
      ),
    );

    return tester.widget<Text>(find.byType(Text));
  }

  testWidgets('text that fits is shown as is', (tester) async {
    expect((await pump(tester, 'a\nb\nc\nd')).data, 'a\nb\nc\nd');
    expect((await pump(tester, 'a')).data, 'a');
  });

  testWidgets('hidden lines after a line break are marked with an ellipsis', (tester) async {
    expect((await pump(tester, 'a\nb\nc\nd\ne')).data, 'a\nb\nc\nd…');
  });

  testWidgets('blank lines before the cut are dropped', (tester) async {
    expect((await pump(tester, 'a\nb\n\n\n\nc')).data, 'a\nb…');
  });

  testWidgets('wrapped lines count towards the limit', (tester) async {
    expect((await pump(tester, 'aaaa bbbb\ncc\ndd\nee\nff', width: 50)).data, 'aaaa bbbb\ncc\ndd…');
  });

  testWidgets('a cut in the middle of a paragraph is left to the text overflow', (tester) async {
    final text = await pump(tester, 'aaaa bbbb cccc dddd eeee ffff', width: 50);

    expect(text.data, 'aaaa bbbb cccc dddd eeee ffff');
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 4);
  });

  testWidgets('never takes more than the allowed lines', (tester) async {
    await pump(tester, 'aaaaa\nbbbbb\nccccc\nddddd\neeeee', width: 50);

    expect(tester.getSize(find.byType(Text)).height, 4 * fontSize);
  });
}
