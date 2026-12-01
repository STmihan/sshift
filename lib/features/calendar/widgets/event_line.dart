import 'package:flutter/material.dart';

import '../../../core/theme/theme_context.dart';
import '../layout/cell_text_styles.dart';
import '../layout/day_item.dart';
import '../layout/month_layout.dart';

class EventLine extends StatelessWidget {
  const EventLine({required this.item, required this.onDark, super.key});

  final DayItem item;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lines = item.titleFit?.lines ?? 1;
    final fontSize = item.titleFit?.fontSize ?? eventFontSizes.first;
    final maxScale = item.titleHeight / (fontSize * cellTextLineFactor * lines);

    return Padding(
      padding: const EdgeInsets.only(left: eventInset),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: eventDotSize,
            child: Container(
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: cellTextVerticalInset),
              child: SizedBox(
                height: (item.titleHeight - 2 * cellTextVerticalInset) / lines,
                child: Center(
                  child: Container(
                    width: eventDotSize,
                    height: eventDotSize,
                    decoration: BoxDecoration(color: p.event, shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: eventDotGap),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                item.event!.title,
                maxLines: lines,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: maxScale),
                softWrap: lines > 1,
                style: cellTitleStyle(fontSize).copyWith(color: onDark ? p.onAccent : p.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
