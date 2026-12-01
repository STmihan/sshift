import 'package:flutter/material.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/utils/formatters.dart';
import '../../schedule/shift_appearance.dart';
import '../layout/cell_text_styles.dart';
import '../layout/day_item.dart';
import '../layout/month_layout.dart';

class ShiftChip extends StatelessWidget {
  const ShiftChip({required this.item, required this.appearance, super.key});

  final DayItem item;
  final ShiftAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final tint = context.tint(appearance.color);
    final style = TextStyle(
      fontSize: shiftTitleFontSizes.first,
      height: 1,
      fontWeight: FontWeight.w500,
      color: tint.text,
    );
    final fit = item.titleFit;

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: item.titleHeight,
            color: tint.strong,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: shiftTitleInset),
            child: fit == null
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      appearance.icon,
                      maxLines: 1,
                      softWrap: false,
                      style: style.copyWith(fontWeight: FontWeight.w600),
                    ),
                  )
                : Text(
                    appearance.title!,
                    maxLines: fit.lines,
                    textAlign: TextAlign.center,
                    style: cellTitleStyle(fit.fontSize).copyWith(color: tint.text),
                  ),
          ),
          if (item.showTime)
            Container(
              height: lineHeight,
              color: tint.soft,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: shiftTitleInset),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatTimeCompact(context, item.shift!.startMinute),
                  maxLines: 1,
                  softWrap: false,
                  style: style,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
