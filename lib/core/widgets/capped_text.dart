import 'package:flutter/material.dart';

class CappedText extends StatelessWidget {
  const CappedText(this.text, {required this.maxLines, required this.style, super.key});

  static const _ellipsis = '…';

  final String text;
  final int maxLines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Text(
        _visibleText(context, constraints.maxWidth),
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }

  String _visibleText(BuildContext context, double width) {
    final merged = DefaultTextStyle.of(context).style.merge(style);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: MediaQuery.boldTextOf(context) ? merged.copyWith(fontWeight: FontWeight.bold) : merged,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
    )..layout(maxWidth: width);

    if (!painter.didExceedMaxLines) {
      painter.dispose();

      return text;
    }

    final lastLine = painter.getPositionForOffset(Offset(width, painter.height - 1));
    final end = painter.getLineBoundary(lastLine).end;

    painter.dispose();

    final endsWithLineBreak = end < text.length && text[end] == '\n';

    return endsWithLineBreak ? '${text.substring(0, end).trimRight()}$_ellipsis' : text;
  }
}
